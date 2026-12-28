import { test } from "node:test";
import assert from "node:assert/strict";
import { handleAccountDeletionWorker } from "../_shared/account_deletion_worker.ts";

const url = "https://sxbxfjqgoddzhtcyhalw.supabase.co";
const config = { url, serviceKey: "service-fixture", enabled: true };
const owner = "00000000-0000-4000-8000-000000000001";
const id = "00000000-0000-4000-8000-000000000002";
const workerRequest = () => new Request(`${url}/functions/v1/account-deletion-worker`, {
  method: "POST", headers: { Authorization: "Bearer service-fixture" },
});

test("worker interno rechaza credenciales de un cliente y otro entorno", async () => {
  const forbidden = async () => { throw new Error("no se esperaba acceso a la infraestructura"); };
  assert.equal((await handleAccountDeletionWorker(new Request(url, { method: "POST" }), config, forbidden, forbidden)).status, 403);
  assert.equal((await handleAccountDeletionWorker(workerRequest(), { ...config, url: "https://other.invalid" }, forbidden, forbidden)).status, 503);
});

test("un ticket de programación se consume antes de procesar y no se reutiliza", async () => {
  const ticket = "T".repeat(43);
  let valid = true;
  let processed = 0;
  const transport: typeof fetch = async (input, init) => {
    const address = String(input);
    if (address.endsWith("consume_account_deletion_dispatch_ticket")) {
      assert.deepEqual(JSON.parse(String(init?.body)), { p_ticket: ticket });
      const result = valid;
      valid = false;
      return Response.json(result);
    }
    if (address.endsWith("process_account_deletion_requests")) {
      processed++;
      return Response.json(0);
    }
    if (address.endsWith("claim_account_deletion_external_job")) return Response.json(null);
    throw new Error("unexpected");
  };
  const scheduledRequest = () => new Request(url, { method: "POST", headers: { "X-EntrenaOP-Deletion-Ticket": ticket } });
  assert.equal((await handleAccountDeletionWorker(scheduledRequest(), config, async () => {}, transport)).status, 200);
  assert.equal((await handleAccountDeletionWorker(scheduledRequest(), config, async () => {}, transport)).status, 403);
  assert.equal(processed, 1);
});

test("el worker protege la fotografía de una sesión y reintenta si se pierde la confirmación SQL", async () => {
  const image = { path: owner + "/" + id + ".jpg", source_id: crypto.randomUUID(), destination: "history/" + id + ".jpg" };
  let lease: string;
  let verified = 0;
  let removals = 0;
  const transport: typeof fetch = async (input, init) => {
    const url = String(input);
    if (url.endsWith("process_account_deletion_requests")) return Response.json(1);
    if (url.endsWith("claim_account_deletion_external_job")) {
      lease = JSON.parse(String(init?.body)).p_lease;
      return Response.json({ id, owner_id: owner, kind: "history_image", files: [], image: { ...image, copied: verified > 0 } });
    }
    if (url.endsWith("/object/copy")) {
      assert.equal(verified, 0);
      return new Response(null, { status: 200 });
    }
    if (url.endsWith("/" + image.path) || url.endsWith("/" + image.destination)) {
      return new Response("imagen", { headers: { "content-type": "image/jpeg" } });
    }
    if (url.endsWith("verify_account_deletion_image")) {
      const body = JSON.parse(String(init?.body));
      assert.equal(body.p_source, image.source_id);
      assert.equal(body.p_id, id);
      assert.equal(body.p_lease, lease!);
      assert.match(body.p_digest, /^[0-9a-f]{64}$/);
      return Response.json(++verified > 1);
    }
    if (url.endsWith("/storage/v1/object/trainer-exercise-images")) {
      assert.equal(init?.method, "DELETE");
      assert.deepEqual(JSON.parse(String(init.body)), { prefixes: [image.path] });
      removals++;
      return Response.json([]);
    }
    if (url.endsWith("finish_account_deletion_external_job")) return Response.json(removals ? "completed" : "review");
    throw new Error("unexpected");
  };
  const run = async () => (await handleAccountDeletionWorker(workerRequest(), config, async () => {}, transport)).json();
  assert.deepEqual(await run(), { processed: 1, state: "review", externalCallFailed: true });
  assert.equal(removals, 0);
  assert.deepEqual(await run(), { processed: 1, state: "completed", externalCallFailed: false });
  assert.equal(removals, 1);
});

test("elimina solo las rutas privadas selladas por SQL y revalida el estado", async () => {
  const calls: string[] = [];
  const path = `${owner}/photo.jpg`;
  let lease: string;
  const transport: typeof fetch = async (input, init) => {
    const address = String(input); calls.push(address);
    if (address.endsWith("process_account_deletion_requests")) return Response.json(1);
    if (address.endsWith("claim_account_deletion_external_job")) {
      lease = JSON.parse(String(init?.body)).p_lease;
      return Response.json({ id, owner_id: owner, kind: "media", files: [{ bucket: "profile-photos", path }] });
    }
    if (address.endsWith("object/profile-photos")) {
      assert.equal(init?.method, "DELETE");
      assert.deepEqual(JSON.parse(String(init?.body)), { prefixes: [path] });
      return Response.json([]);
    }
    if (address.endsWith("finish_account_deletion_external_job")) {
      assert.deepEqual(JSON.parse(String(init?.body)), { p_id: id, p_lease: lease! });
      return Response.json("completed");
    }
    throw new Error("unexpected");
  };
  const response = await handleAccountDeletionWorker(workerRequest(), config, async () => {}, transport);
  assert.deepEqual(await response.json(), { processed: 1, state: "completed", externalCallFailed: false });
  assert.equal(calls.length, 4);
});

test("no acepta rutas de otra cuenta ni concede borrado por fallo de almacenamiento", async () => {
  let deleted = 0;
  const denied: typeof fetch = async (input) => {
    if (String(input).endsWith("process_account_deletion_requests")) return Response.json(0);
    if (String(input).endsWith("claim_account_deletion_external_job")) return Response.json({
      id, owner_id: owner, kind: "media", files: [{ bucket: "profile-photos", path: `${id}/photo.jpg` }],
    });
    deleted++;
    return Response.json({});
  };
  assert.equal((await handleAccountDeletionWorker(workerRequest(), config, async () => {}, denied)).status, 503);
  assert.equal(deleted, 0);
  const failure: typeof fetch = async (input) => {
    const address = String(input);
    if (address.endsWith("process_account_deletion_requests")) return Response.json(0);
    if (address.endsWith("claim_account_deletion_external_job")) return Response.json({
      id, owner_id: owner, kind: "media", files: [{ bucket: "profile-photos", path: `${owner}/photo.jpg` }],
    });
    if (address.includes("/storage/")) return new Response(null, { status: 503 });
    return Response.json("review");
  };
  assert.deepEqual(await (await handleAccountDeletionWorker(workerRequest(), config, async () => {}, failure)).json(),
    { processed: 0, state: "review", externalCallFailed: true });
});

test("revoca la conexión Garmin mediante el servicio existente y comprueba el estado SQL", async () => {
  let revoked: string | null = null;
  const transport: typeof fetch = async (input) => {
    const address = String(input);
    if (address.endsWith("process_account_deletion_requests")) return Response.json(0);
    if (address.endsWith("claim_account_deletion_external_job")) return Response.json({ id, owner_id: owner, kind: "device_connection", files: [] });
    if (address.endsWith("finish_account_deletion_external_job")) return Response.json("review");
    throw new Error("unexpected");
  };
  const response = await handleAccountDeletionWorker(workerRequest(), config, async (value) => { revoked = value; }, transport);
  assert.equal(revoked, owner);
  assert.equal((await response.json()).state, "review");
});

test("una baja comercial registra la observación de Stripe sin eliminar los recibos", async () => {
  const account = "acct_1UV6mYPhGz4xntMQ";
  const subscriptionId = "sub_DeletionFixture";
  const order = { order_id: id, customer_id: "cus_DeletionFixture", subscription_id: subscriptionId, session_id: null, account_id: account };
  let recorded = 0;
  let writes = 0;
  let lease: string;
  const transport: typeof fetch = async (input, init) => {
    const address = String(input);
    if (address.endsWith("process_account_deletion_requests")) return Response.json(0);
    if (address.endsWith("claim_account_deletion_external_job")) {
      lease = JSON.parse(String(init?.body)).p_lease;
      return Response.json({ id, owner_id: owner, kind: "billing", files: [], billing_order: order });
    }
    if (address === "https://api.stripe.com/v1/account") return Response.json({ id: account });
    if (address === `https://api.stripe.com/v1/subscriptions/${subscriptionId}`) {
      if (init?.method === "DELETE") writes++;
      return Response.json({ id: subscriptionId, object: "subscription", customer: order.customer_id, livemode: false,
        metadata: { eop_buyer: owner, eop_order: id, eop_contract: id, eop_seller: account, eop_circuit: "platform_access", eop_namespace: "entrenaop-dev" },
        schedule: null, pending_update: null, status: writes>0 ? "canceled" : "active", cancel_at_period_end: false });
    }
    if (address.endsWith("record_account_deletion_stripe_check")) {
      assert.deepEqual(JSON.parse(String(init?.body)), { p_id: id, p_lease: lease!, p_order: id });
      recorded++;
      return Response.json(true);
    }
    if (address.endsWith("finish_account_deletion_external_job")) return Response.json("review");
    throw new Error("unexpected");
  };
  const response = await handleAccountDeletionWorker(workerRequest(), { ...config, stripeKey: "sk_test_Fixture" }, async () => {}, transport);
  assert.deepEqual(await response.json(), { processed: 0, state: "review", externalCallFailed: false });
  assert.equal(recorded, 1);
  assert.equal(writes, 1);
});

test("la baja de tienda registra la ausencia del cliente y protege los alias de otra cuenta", async () => {
  const projectId = "projFixture";
  const customerUrl = `https://api.revenuecat.com/v2/projects/${projectId}/customers/${owner}`;
  for (const disposition of ["removed", "shared"] as const) {
    let lease: string;
    let recorded = 0;
    const transport: typeof fetch = async (input, init) => {
      const address = String(input);
      if (address.endsWith("process_account_deletion_requests")) return Response.json(1);
      if (address.endsWith("claim_account_deletion_external_job")) {
        lease = JSON.parse(String(init?.body)).p_lease;
        return Response.json({ id, owner_id: owner, kind: "store_billing", files: [] });
      }
      if (address === customerUrl) {
        assert.equal(init?.method, "GET");
        return disposition === "removed" ? new Response(null, { status: 404 }) :
          Response.json({ object: "customer", id, project_id: projectId });
      }
      if (address.endsWith("record_account_deletion_store_check")) {
        assert.deepEqual(JSON.parse(String(init?.body)), {
          p_id: id, p_lease: lease!, p_disposition: disposition,
        });
        recorded++;
        return Response.json(true);
      }
      if (address.endsWith("finish_account_deletion_external_job")) {
        return Response.json(disposition === "removed" ? "completed" : "review");
      }
      throw new Error("unexpected");
    };
    const response = await handleAccountDeletionWorker(workerRequest(), {
      ...config, revenuecatProjectId: projectId, revenuecatDeletionKey: "sk_Fixture",
    }, async () => {}, transport);
    assert.deepEqual(await response.json(), {
      processed: 1, state: disposition === "removed" ? "completed" : "review", externalCallFailed: false,
    });
    assert.equal(recorded, 1);
  }
});
