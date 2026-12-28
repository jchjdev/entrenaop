/** El almacenamiento físico cambia. La clave lógica congelada en el historial
 * y el permiso para leerla siguen perteneciendo al circuito de entrenamientos. */
export type HistoryImage = { path: string; destination: string; source_id: string; copied?: boolean };
const id = "[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}";
const image = new RegExp("^" + id + "[.]jpg$");
const neutral = new RegExp("^history/" + id + "[.]jpg$");
const maxBytes = 512000;

export function validHistoryImage(file: HistoryImage, owner: string): boolean {
  return !!file && typeof file.path === "string" && file.path.startsWith(owner + "/") &&
    image.test(file.path.slice(owner.length + 1)) && typeof file.destination === "string" &&
    neutral.test(file.destination) && typeof file.source_id === "string" && new RegExp("^" + id + "$").test(file.source_id);
}

export async function archiveHistoryImage(
  file: HistoryImage,
  storageUrl: string,
  serviceKey: string,
  verify: (digest: string) => Promise<boolean>,
  fetcher: typeof fetch,
): Promise<void> {
  const bucket = "trainer-exercise-images";
  const headers = { apikey: serviceKey, Authorization: "Bearer " + serviceKey };
  const options = { headers, redirect: "error" as const, signal: AbortSignal.timeout(30000) };
  async function read(path: string) {
    const response = await fetcher(storageUrl + "/object/authenticated/" + bucket + "/" + path, options);
    if (!response.ok || response.headers.get("content-type")?.split(";")[0] !== "image/jpeg" ||
        Number(response.headers.get("content-length")) > maxBytes) throw new Error("archive_read_failed");
    const bytes = new Uint8Array(await response.arrayBuffer());
    if (bytes.length === 0 || bytes.length > maxBytes) throw new Error("archive_invalid_size");
    return bytes;
  }
  const original = await read(file.path);
  // Crear sin upsert. Tras una respuesta perdida, se valida la copia previa.
  if (file.copied !== true) {
    const copy = await fetcher(storageUrl + "/object/copy", {
      ...options, method: "POST", headers: { ...headers, "Content-Type": "application/json" },
      body: JSON.stringify({ bucketId: bucket, sourceKey: file.path, destinationKey: file.destination }),
    });
    if (!copy.ok && copy.status !== 409 && copy.status !== 400) throw new Error("archive_copy_failed");
  }
  const saved = await read(file.destination);
  if (saved.length !== original.length || !saved.every((byte, i) => byte === original[i])) {
    throw new Error("archive_bytes_changed");
  }
  const hash = new Uint8Array(await crypto.subtle.digest("SHA-256", original));
  const digest = Array.from(hash, (byte) => byte.toString(16).padStart(2, "0")).join("");
  // Antes de retirar el original SQL confirma la copia y habilita su lectura
  // con las autorizaciones de la ruta original, incluso si hay un corte después.
  if (!await verify(digest)) throw new Error("archive_not_verified");
  const removal = await fetcher(storageUrl + "/object/" + bucket, {
    ...options, method: "DELETE", headers: { ...headers, "Content-Type": "application/json" },
    body: JSON.stringify({ prefixes: [file.path] }),
  });
  if (!removal.ok) throw new Error("archive_source_pending");
}
