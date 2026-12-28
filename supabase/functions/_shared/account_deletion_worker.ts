import { stopDeletionRenewal, type DeletionBillingOrder } from "./trainer_commerce/account_deletion.ts";
import { StripeSandboxCheckout } from "./trainer_commerce/stripe_sandbox.ts";
import { deleteExclusiveStoreCustomer } from "./revenuecat_account_deletion.ts";
import { archiveHistoryImage, validHistoryImage, type HistoryImage } from "./history_image_archive.ts";

export type AccountDeletionWorkerConfig = {
  url: string;
  serviceKey: string;
  enabled: boolean;
  stripeKey?: string;
  revenuecatProjectId?: string;
  revenuecatDeletionKey?: string;
};

type ExternalJob = {
  id: string;
  owner_id: string;
  kind: "media" | "history_image" | "device_connection" | "billing" | "store_billing";
  image?: HistoryImage;
  files: Array<{ bucket: string; path: string }>;
  billing_order?: DeletionBillingOrder;
};

const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const privateBuckets = new Set(["profile-photos", "exercise-images-private", "trainer-directory"]);
const developmentUrl = "https://sxbxfjqgoddzhtcyhalw.supabase.co";

function parseJob(value: unknown): ExternalJob {
  if (!value || typeof value !== "object") throw new Error("invalid_job");
  const job = value as ExternalJob;
  if (!uuid.test(job.id) || !uuid.test(job.owner_id) ||
    !["media", "history_image", "device_connection", "billing", "store_billing"].includes(job.kind) ||
    (job.kind === "history_image" && (!job.image || !validHistoryImage(job.image, job.owner_id))) ||
    !Array.isArray(job.files) || job.files.length > 20 ||
    (job.kind !== "media" && job.files.length !== 0) ||
    (job.kind === "billing" && (!job.billing_order || typeof job.billing_order !== "object")) ||
    (job.kind === "media" && job.files.length === 0)) throw new Error("invalid_job");
  for (const file of job.files) {
    if (!file || !privateBuckets.has(file.bucket) || typeof file.path !== "string" ||
      !file.path.startsWith(`${job.owner_id}/`) || file.path.length > 300 ||
      !file.path.split("/").every((part) => /^[A-Za-z0-9_.-]+$/.test(part) && part !== "." && part !== "..")) {
      throw new Error("invalid_private_file");
    }
  }
  return job;
}

/** Trabajo interno. La persona y los destinos proceden exclusivamente de la cola SQL. */
export async function handleAccountDeletionWorker(
  request: Request,
  config: AccountDeletionWorkerConfig,
  finishGarminDisconnect: (owner: string) => Promise<void>,
  fetcher: typeof fetch = fetch,
): Promise<Response> {
  if (!config.enabled || config.url !== developmentUrl || !config.serviceKey) {
    return Response.json({ code: "worker_disabled" }, { status: 503 });
  }
  if (request.method !== "POST") {
    return Response.json({ code: "forbidden" }, { status: 403 });
  }
  const headers = { apikey: config.serviceKey, Authorization: `Bearer ${config.serviceKey}`, "Content-Type": "application/json" };
  async function rpc(name: string, input: Record<string, unknown> = {}) {
    const response = await fetcher(`${config.url}/rest/v1/rpc/${name}`, {
      method: "POST", headers, body: JSON.stringify(input), redirect: "error", signal: AbortSignal.timeout(10000),
    });
    if (!response.ok) throw new Error("database_unavailable");
    return await response.json();
  }
  try {
    if (request.headers.get("Authorization") !== `Bearer ${config.serviceKey}`) {
      const ticket = request.headers.get("X-EntrenaOP-Deletion-Ticket");
      if (!ticket || !/^[A-Za-z0-9_-]{43}$/.test(ticket) ||
        await rpc("consume_account_deletion_dispatch_ticket", { p_ticket: ticket }) !== true) {
        return Response.json({ code: "forbidden" }, { status: 403 });
      }
    }
    const processed = await rpc("process_account_deletion_requests");
    const lease = crypto.randomUUID();
    const raw = await rpc("claim_account_deletion_external_job", { p_lease: lease });
    if (raw === null) return Response.json({ processed });
    const job = parseJob(raw);
    let externalCallFailed = false;
    try {
      if (job.kind === "history_image") {
        const image = job.image!;
        await archiveHistoryImage(image, config.url + "/storage/v1", config.serviceKey, async (digest) =>
          await rpc("verify_account_deletion_image", {
            p_id: job.id, p_lease: lease, p_source: image.source_id, p_digest: digest,
          }) === true, fetcher);
      } else if (job.kind === "device_connection") {
        await finishGarminDisconnect(job.owner_id);
      } else if (job.kind === "store_billing") {
        const disposition = await deleteExclusiveStoreCustomer(job.owner_id, {
          projectId: config.revenuecatProjectId ?? "", secretKey: config.revenuecatDeletionKey ?? "",
        }, fetcher);
        if (disposition !== "pending" && await rpc("record_account_deletion_store_check", {
          p_id: job.id, p_lease: lease, p_disposition: disposition,
        }) !== true) throw new Error("store_check_not_recorded");
      } else if (job.kind === "billing") {
        const order = job.billing_order!;
        const stripe = new StripeSandboxCheckout({
          secretKey: config.stripeKey ?? "", platformAccountId: "acct_1UV6mYPhGz4xntMQ",
          namespace: "entrenaop-dev", returnUrl: "https://trainer.entrenaop.es/#/subscription",
        }, fetcher);
        await stopDeletionRenewal(stripe, job.owner_id, order);
        if (await rpc("record_account_deletion_stripe_check", { p_id: job.id, p_lease: lease, p_order: order.order_id }) !== true) {
          throw new Error("billing_check_not_recorded");
        }
      } else {
        // SQL comprueba después que los objetos realmente hayan desaparecido.
        // La respuesta HTTP favorable por sí sola no acredita una eliminación.
        const buckets = [...new Set(job.files.map((file) => file.bucket))];
        for (const bucket of buckets) {
          const prefixes = job.files.filter((file) => file.bucket === bucket).map((file) => file.path);
          const result = await fetcher(`${config.url}/storage/v1/object/${bucket}`, {
            method: "DELETE", headers, body: JSON.stringify({ prefixes }),
            redirect: "error", signal: AbortSignal.timeout(10000),
          });
          if (!result.ok) throw new Error("storage_unavailable");
        }
      }
    } catch {
      externalCallFailed = true;
    }
    const state = await rpc("finish_account_deletion_external_job", { p_id: job.id, p_lease: lease });
    return Response.json({ processed, state, externalCallFailed });
  } catch {
    return Response.json({ code: "worker_unavailable" }, { status: 503 });
  }
}
