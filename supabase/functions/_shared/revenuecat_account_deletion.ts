export type StoreDeletionDisposition = "removed" | "shared" | "pending";

const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const anonymous = /^\$RCAnonymousID:[0-9a-f]{32}$/i;
const origin = "https://api.revenuecat.com";
type Json = Record<string, unknown>;

function object(value: unknown): Json {
  if (!value || typeof value !== "object" || Array.isArray(value)) throw new Error("store_invalid_response");
  return value as Json;
}

/** Solo se retira un cliente de RevenueCat si pertenece exclusivamente al
 * titular eliminado. Las identidades de EntrenaOP que comparten un cliente
 * conservan sus datos y requieren resolver la desvinculación con el proveedor. */
export async function deleteExclusiveStoreCustomer(
  owner: string,
  config: { projectId: string; secretKey: string },
  fetcher: typeof fetch = fetch,
): Promise<StoreDeletionDisposition> {
  if (!uuid.test(owner) || !/^proj[A-Za-z0-9_-]+$/.test(config.projectId) || !/^sk_[A-Za-z0-9_-]+$/.test(config.secretKey)) {
    throw new Error("store_deletion_not_configured");
  }
  const projectPath = `/v2/projects/${config.projectId}/customers`;
  const customerPath = `${projectPath}/${encodeURIComponent(owner)}`;
  async function request(path: string, method = "GET") {
    const url = new URL(path, origin);
    if (url.origin !== origin || url.username || url.password || url.hash) throw new Error("store_invalid_path");
    return await fetcher(url.href, { method, headers: { Authorization: `Bearer ${config.secretKey}`, Accept: "application/json" },
      redirect: "error", signal: AbortSignal.timeout(8000) });
  }
  async function customer(): Promise<Json | null> {
    const response = await request(customerPath);
    if (response.status === 404) return null;
    if (!response.ok) throw new Error("store_customer_unavailable");
    const value = object(await response.json());
    if (value.object !== "customer" || value.project_id !== config.projectId || typeof value.id !== "string") {
      throw new Error("store_customer_mismatch");
    }
    return value;
  }
  const initial = await customer();
  if (!initial) return "removed";
  const canonical = initial.id as string;
  // Otro identificador personalizado puede representar otra cuenta activa.
  if (canonical !== owner && !anonymous.test(canonical)) return "shared";
  const aliasesPath = `${customerPath}/aliases`;
  const aliases = new Set<string>([canonical]);
  let page: string | null = `${aliasesPath}?limit=100`;
  let pages = 0;
  while (page) {
    const url = new URL(page, origin);
    if (url.origin !== origin || url.pathname !== aliasesPath || url.username || url.password || url.hash ||
      [...url.searchParams.keys()].some((key) => key !== "limit" && key !== "starting_after") || ++pages > 20) {
      throw new Error("store_alias_pagination_invalid");
    }
    const response = await request(url.href);
    if (!response.ok) throw new Error("store_aliases_unavailable");
    const value = object(await response.json());
    if (value.object !== "list" || !Array.isArray(value.items) || (value.next_page !== null && typeof value.next_page !== "string")) {
      throw new Error("store_invalid_aliases");
    }
    for (const raw of value.items) {
      const alias = object(raw);
      if (alias.object !== "customer.alias" || typeof alias.id !== "string" || alias.id.length === 0) throw new Error("store_invalid_alias");
      if (alias.id !== owner && !anonymous.test(alias.id)) return "shared";
      aliases.add(alias.id);
    }
    page = value.next_page as string | null;
  }
  if (!aliases.has(owner)) throw new Error("store_owner_not_confirmed");
  // El proveedor elimina al cliente y todos sus alias de forma asíncrona.
  // Una respuesta favorable a DELETE todavía no acredita el borrado.
  const deletion = await request(customerPath, "DELETE");
  if (deletion.status !== 200 && deletion.status !== 404) throw new Error("store_deletion_unavailable");
  return await customer() === null ? "removed" : "pending";
}
