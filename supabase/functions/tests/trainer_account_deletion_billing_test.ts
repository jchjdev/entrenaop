import { test } from "node:test";
import assert from "node:assert/strict";
import { stopDeletionRenewal, type DeletionBillingOrder } from "../_shared/trainer_commerce/account_deletion.ts";
import { StripeSandboxCheckout } from "../_shared/trainer_commerce/stripe_sandbox.ts";

const owner = "00000000-0000-4000-8000-000000000001";
const order: DeletionBillingOrder = {
  order_id: "00000000-0000-4000-8000-000000000002", customer_id: "cus_DeletionFixture",
  subscription_id: "sub_DeletionFixture", session_id: null, account_id: "acct_DeletionFixture",
};
const metadata = { eop_buyer: owner, eop_order: order.order_id, eop_contract: order.order_id,
  eop_seller: order.account_id, eop_namespace: "entrenaop-dev", eop_circuit: "platform_access" };
const subscription = { id: order.subscription_id, object: "subscription", livemode: false,
  customer: order.customer_id, metadata, status: "active", cancel_at_period_end: false,
  schedule: null, pending_update: null };

const adapter = (transport: typeof fetch) => new StripeSandboxCheckout({
  secretKey: "sk_test_Fixture", platformAccountId: order.account_id,
  namespace: "entrenaop-dev", returnUrl: "https://trainer.entrenaop.es/#/subscription",
}, transport);

test("detiene renovaciones sin generar devoluciones y el reintento es inocuo", async () => {
  let stopped = false;
  let writes = 0;
  const stripe = adapter(async (input, init) => {
    if (String(input).endsWith("/account")) return Response.json({ id: order.account_id });
    assert.ok(String(input).endsWith(`/subscriptions/${order.subscription_id}`));
    if (init?.method === "DELETE") {
      writes++;
      assert.equal(String(init.body), "invoice_now=false&prorate=false");
      stopped = true;
    }
    return Response.json({ ...subscription, status: stopped ? "canceled" : "active" });
  });
  await stopDeletionRenewal(stripe, owner, order);
  await stopDeletionRenewal(stripe, owner, order);
  assert.equal(writes, 1);
});

test("rechaza suscripciones ajenas, de producción o con una agenda de Stripe ajena", async () => {
  for (const mismatch of [{ customer: "cus_Other" }, { livemode: true }, { metadata: { ...metadata, eop_buyer: order.order_id } },
    { schedule: "sub_sched_Fixture" }]) {
    const stripe = adapter(async (input, init) => {
      assert.equal(init?.method, "GET");
      return Response.json(String(input).endsWith("/account") ? { id: order.account_id } : { ...subscription, ...mismatch });
    });
    await assert.rejects(() => stopDeletionRenewal(stripe, owner, order));
  }
});

test("cancela una agenda vinculada y comprueba la suscripción sin facturación final", async () => {
  const scheduleId = "sub_sched_Fixture";
  let stopped = false;
  let writes = 0;
  await stopDeletionRenewal(adapter(async (input, init) => {
    const address = String(input);
    if (address.endsWith("/account")) return Response.json({ id: order.account_id });
    if (address.includes("subscription_schedules/")) {
      if (address.endsWith("/cancel")) {
        assert.equal(init?.method, "POST");
        assert.equal(String(init.body), "invoice_now=false&prorate=false");
        writes++;
        stopped = true;
      }
      return Response.json({ id: scheduleId, object: "subscription_schedule", livemode: false,
        customer: order.customer_id, subscription: stopped ? null : order.subscription_id, status: stopped ? "canceled" : "active" });
    }
    assert.equal(init?.method, "GET");
    return Response.json({ ...subscription, schedule: stopped ? null : scheduleId, status: stopped ? "canceled" : "active" });
  }), owner, order);
  assert.equal(writes, 1);
});

test("cancelar una actualización pendiente no crea un cargo nuevo", async () => {
  let canceled = false;
  await stopDeletionRenewal(adapter(async (input, init) => {
    if (String(input).endsWith("/account")) return Response.json({ id: order.account_id });
    if (init?.method === "DELETE") {
      assert.equal(String(init.body), "invoice_now=false&prorate=false");
      canceled = true;
    }
    return Response.json({ ...subscription, pending_update: { expires_at: 123 }, status: canceled ? "canceled" : "active" });
  }), owner, order);
  assert.equal(canceled, true);
});

test("expira checkout sin cobrar y cancela el que se haya completado entretanto", async () => {
  const checkout = { ...order, session_id: "cs_test_DeletionFixture", subscription_id: null };
  const session = { id: checkout.session_id, object: "checkout.session", livemode: false,
    customer: order.customer_id, client_reference_id: order.order_id, metadata, mode: "subscription" };
  let expired = 0;
  await stopDeletionRenewal(adapter(async (input, init) => {
    const address = String(input);
    if (address.endsWith("/account")) return Response.json({ id: order.account_id });
    assert.ok(address.includes(`/checkout/sessions/${checkout.session_id}`));
    if (address.endsWith("/expire")) { expired++; assert.equal(init?.method,"POST"); }
    return Response.json({ ...session, status: expired ? "expired" : "open", subscription: null });
  }), owner, checkout);
  assert.equal(expired, 1);
  let canceled = false;
  await stopDeletionRenewal(adapter(async (input, init) => {
    const address = String(input);
    if (address.endsWith("/account")) return Response.json({ id: order.account_id });
    if (address.includes("checkout/sessions/")) return Response.json({ ...session, status: "complete", subscription: order.subscription_id });
    if (init?.method === "DELETE") canceled = true;
    return Response.json({ ...subscription, status: canceled ? "canceled" : "active" });
  }), owner, checkout);
  assert.equal(canceled, true);
});
