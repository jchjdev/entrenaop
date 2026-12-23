import { requireThat } from "./model.ts";
import type { Context } from "./model.ts";
import type { CommerceRpc } from "./platform_checkout.ts";
import type { StripeSandboxCheckout } from "./stripe_sandbox.ts";
import { resource, resolveInvoiceCharge } from "./invoice_charge.ts";

export async function reconcileDispute(
  stripe: StripeSandboxCheckout,
  rpc: CommerceRpc,
  context: Context,
  objectId: string,
): Promise<void> {
  // El estado del recurso es canónico, incluso si un aviso anterior llega tarde.
  const observedAt = new Date().toISOString();
  const dispute = await stripe.request(context, `disputes/${resource(objectId, "du")}`);
  requireThat(dispute.id === objectId && dispute.livemode === false, "dispute_scope_mismatch");
  const chargeId = resource(dispute.charge, "ch");
  const evidence = await resolveInvoiceCharge(stripe, context, chargeId);
  if (!evidence) return;
  const { charge, customerId, intentId, invoiceId, invoice, subscriptionId } = evidence;
  requireThat(dispute.payment_intent === intentId && dispute.currency === charge.currency &&
    Number.isSafeInteger(dispute.amount) && Number(dispute.amount) > 0 &&
    Number(dispute.amount) <= Number(charge.amount), "dispute_evidence_mismatch");
  requireThat(typeof dispute.status === "string" && [
    "warning_needs_response", "warning_under_review", "warning_closed", "needs_response",
    "under_review", "appeal_needs_response", "appeal_under_review", "won", "lost", "prevented",
  ].includes(dispute.status), "invalid_dispute_status");
  await rpc("dispute", {
    dispute_id: objectId,
    charge_id: chargeId,
    invoice_id: invoiceId,
    subscription_id: subscriptionId,
    customer_id: customerId,
    amount: charge.amount,
    disputed_amount: dispute.amount,
    billing_reason: invoice.billing_reason,
    status: dispute.status,
    observed_at: observedAt,
  });
}
