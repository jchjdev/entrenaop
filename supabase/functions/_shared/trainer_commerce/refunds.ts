import { requireThat } from "./model.ts";
import type { Context } from "./model.ts";
import { row, type CommerceRpc } from "./platform_checkout.ts";
import type { StripeSandboxCheckout } from "./stripe_sandbox.ts";

import { resource, resolveInvoiceCharge } from "./invoice_charge.ts";

// Los avisos de Stripe solo disparan una lectura canónica. Se contabilizan
// exclusivamente devoluciones completadas y vinculadas a la factura original.
export async function reconcileRefund(
  stripe: StripeSandboxCheckout,
  rpc: CommerceRpc,
  context: Context,
  eventType: string,
  objectId: string,
): Promise<void> {
  let chargeId = objectId;
  if (eventType.startsWith("refund.")) {
    const refund = await stripe.request(context, `refunds/${resource(objectId, "re")}`);
    // Refund no incluye livemode en Endive. El cargo y la factura canónicos
    // sí lo incluyen y acreditan el entorno antes de escribir en el servidor.
    requireThat(refund.livemode !== true && refund.id === objectId, "refund_scope_mismatch");
    chargeId = resource(refund.charge, "ch");
  }
  const evidence = await resolveInvoiceCharge(stripe, context, chargeId);
  if (!evidence) return;
  const { charge, intentId, customerId, invoiceId, invoice, subscriptionId } = evidence;
  const refunds = await stripe.request(context, `refunds?charge=${chargeId}&limit=100`);
  requireThat(Array.isArray(refunds.data) && refunds.has_more === false &&
    Number.isSafeInteger(charge.amount) && Number(charge.amount) > 0 && charge.currency === "eur",
  "refund_evidence_incomplete");
  let refunded = 0;
  for (const value of refunds.data) {
    const refund = row(value);
    requireThat(refund.livemode !== true && refund.charge === chargeId &&
      refund.payment_intent === intentId && refund.currency === charge.currency &&
      Number.isSafeInteger(refund.amount) && Number(refund.amount) > 0,
    "refund_evidence_mismatch");
    if (refund.status === "succeeded") refunded += Number(refund.amount);
  }
  requireThat(refunded <= Number(charge.amount), "refund_amount_mismatch");
  await rpc("refund", {
    charge_id: chargeId,
    invoice_id: invoiceId,
    subscription_id: subscriptionId,
    customer_id: customerId,
    amount: charge.amount,
    refunded_amount: refunded,
    billing_reason: invoice.billing_reason,
  });
}
