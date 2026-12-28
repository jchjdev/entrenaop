import { test } from "node:test";
import assert from "node:assert/strict";
import { archiveHistoryImage, validHistoryImage } from "../_shared/history_image_archive.ts";

const owner = crypto.randomUUID();
const file = {
  path: owner + "/" + crypto.randomUUID() + ".jpg",
  destination: "history/" + crypto.randomUUID() + ".jpg",
  source_id: crypto.randomUUID(),
};
const base = "https://fixture.invalid/storage/v1";
const jpeg = (value: string) => new Response(value, { headers: { "content-type": "image/jpeg" } });

test("no acepta destinos ajenos, rutas manipuladas ni el original como copia", () => {
  assert.ok(validHistoryImage(file, owner));
  assert.equal(validHistoryImage(file, crypto.randomUUID()), false);
  for (const destination of [file.path, "../slide.jpg", "history/../profile.jpg", file.destination + "?other"]) {
    assert.equal(validHistoryImage({ ...file, destination }, owner), false);
  }
});

test("no retira el original por un error de copia, cambio de bytes o confirmación obsoleta", async () => {
  for (const stage of ["copy", "bytes", "verify"]) {
    let removals = 0;
    const fetcher: typeof fetch = async (input, init) => {
      if (init?.method === "DELETE") removals++;
      if (init?.method === "POST") return new Response(null, { status: stage === "copy" ? 503 : 200 });
      return jpeg(stage === "bytes" && String(input).endsWith(file.destination) ? "imageB" : "imageA");
    };
    await assert.rejects(archiveHistoryImage(file, base, "test", async () => false, fetcher),
      new RegExp("archive_" + ({ copy: "copy_failed", bytes: "bytes_changed", verify: "not_verified" }[stage])));
    assert.equal(removals, 0);
  }
});

test("tras perder la respuesta de Storage reutiliza solo una copia idéntica confirmada", async () => {
  const sequence: string[] = [];
  const fetcher: typeof fetch = async (input, init) => {
    const address = String(input);
    if (init?.method === "POST") {
      sequence.push("copy");
      assert.deepEqual(JSON.parse(String(init.body)), {
        bucketId: "trainer-exercise-images", sourceKey: file.path, destinationKey: file.destination,
      });
      return new Response(null, { status: 409 });
    }
    if (init?.method === "DELETE") {
      sequence.push("delete");
      assert.deepEqual(JSON.parse(String(init.body)), { prefixes: [file.path] });
      return Response.json([]);
    }
    sequence.push(address.endsWith(file.path) ? "original" : "archive");
    return jpeg("imageA");
  };
  await archiveHistoryImage(file, base, "test", async (digest) => {
    assert.match(digest, /^[0-9a-f]{64}$/);
    sequence.push("verified");
    return true;
  }, fetcher);
  assert.deepEqual(sequence, ["original", "copy", "archive", "verified", "delete"]);
});
