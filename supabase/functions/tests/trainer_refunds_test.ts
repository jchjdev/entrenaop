import { test } from "node:test";
import assert from "node:assert/strict";
import { createHmac } from "node:crypto";
import { createCommerceHandler } from "../trainer-commerce/handler.ts";

const config = {
  url: "https://sxbxfjqgoddzhtcyhalw.supabase.co",
  anonKey: "Fixture", serviceKey: "Fixture", stripeKey: "rk_test_Fixture",
  webhookSecret: "whsec_Fixture", portalId: "bpc_Fixture", enabled: true,
};

function fixture(refundStatus: string, mismatched = false, dispute = false) {
  const actions: Record<string, unknown>[] = [];
  const fetcher: typeof fetch = async (input, init) => {
    const url = String(input);
    if (url.includes("/rpc/trainer_commerce_server")) {
      actions.push(JSON.parse(String(init?.body)));
      return Response.json({ done: false });
    }
    if (url.endsWith("/disputes/du_Fixture")) return Response.json({
      id: "du_Fixture", livemode: false, charge: "ch_Fixture", payment_intent: "pi_Fixture",
      amount: 2490, currency: "eur", status: refundStatus,
    });
    if (url.endsWith("/charges/ch_Fixture")) return Response.json({
      id: "ch_Fixture", livemode: false, customer: "cus_Fixture",
      payment_intent: "pi_Fixture", amount: 2490, currency: "eur",
    });
    if (url.includes("/invoice_payments?")) return Response.json({
      has_more: false, data: [{ livemode: false, status: "paid", invoice: "in_Fixture",
        amount_paid: 2490, currency: "eur", payment: { type: "payment_intent", payment_intent: "pi_Fixture" } }],
    });
    if (url.endsWith("/invoices/in_Fixture")) return Response.json({
      id: "in_Fixture", livemode: false, status: "paid", customer: mismatched ? "cus_Other" : "cus_Fixture",
      currency: "eur", amount_paid: 2490, billing_reason: "subscription_create",
      parent: { subscription_details: { subscription: "sub_Fixture" } },
    });
    if (url.includes("/refunds?charge=")) return Response.json({ has_more: false, data: [
      { charge: "ch_Fixture", payment_intent: "pi_Fixture", currency: "eur", amount: 500, status: "succeeded" },
      { charge: "ch_Fixture", payment_intent: "pi_Fixture", currency: "eur", amount: 1990, status: refundStatus },
    ] });
    throw new Error("Lectura de Stripe inesperada");
  };
  const timestamp = Math.floor(Date.now() / 1000);
  const body = JSON.stringify({ id: "evt_RefundFixture", type: dispute ? "charge.dispute.updated" : "charge.refunded",
    api_version: "2026-09-30.endive", livemode: false, data: { object: { id: dispute ? "du_Fixture" : "ch_Fixture" } } });
  const signature = createHmac("sha256", config.webhookSecret).update(`${timestamp}.${body}`).digest("hex");
  const request = new Request(config.url + "/functions/v1/trainer-commerce/webhook", {
    method: "POST", headers: { "Stripe-Signature": `t=${timestamp},v1=${signature}` }, body,
  });
  return { actions, response: createCommerceHandler(config, fetcher)(request) };
}

test("solo las devoluciones completadas se contabilizan sobre el cargo y factura originales", async () => {
  for (const [status, amount] of [["pending", 500], ["failed", 500], ["succeeded", 2490]] as const) {
    const { actions, response } = fixture(status);
    assert.equal((await response).status, 200);
    assert.deepEqual(actions.map(action => action.p_action), ["event", "refund", "event_done"]);
    assert.deepEqual(actions[1].p_data, { charge_id: "ch_Fixture", invoice_id: "in_Fixture",
      subscription_id: "sub_Fixture", customer_id: "cus_Fixture", amount: 2490,
      refunded_amount: amount, billing_reason: "subscription_create" });
  }
});

test("una factura de otro comprador no se registra ni se confirma", async () => {
  const { actions, response } = fixture("succeeded", true);
  assert.equal((await response).status, 503);
  assert.deepEqual(actions.map(action => action.p_action), ["event"]);
});

test("los contracargos se concilian con el estado canónico y el pago original", async () => {
  for (const status of ["needs_response", "won", "lost", "warning_closed"]) {
    const { actions, response } = fixture(status, false, true);
    assert.equal((await response).status, 200);
    assert.deepEqual(actions.map(action => action.p_action), ["event", "dispute", "event_done"]);
    const data = actions[1].p_data as Record<string, unknown>;
    assert.equal(data.status, status);
    assert.equal(data.dispute_id, "du_Fixture");
    assert.equal(data.invoice_id, "in_Fixture");
    assert.equal(data.disputed_amount, 2490);
  }
});

test("un contracargo sobre una factura ajena no se registra", async () => {
  const { actions, response } = fixture("lost", true, true);
  assert.equal((await response).status, 503);
  assert.deepEqual(actions.map(action => action.p_action), ["event"]);
});
