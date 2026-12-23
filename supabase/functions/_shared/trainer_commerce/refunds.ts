import { requireThat } from "./model.ts";
import type { Context } from "./model.ts";
import { row, type CommerceRpc } from "./platform_checkout.ts";
import type { StripeSandboxCheckout } from "./stripe_sandbox.ts";

function resource(value: unknown, prefix: string): string {
  requireThat(typeof value === "string" &&
    new RegExp(`^${prefix}_[A-Za-z0-9]+$`).test(value), "invalid_refund_resource");
  return value;
}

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
  const charge = await stripe.request(context, `charges/${resource(chargeId, "ch")}`);
  requireThat(charge.id === chargeId && charge.livemode === false, "refund_scope_mismatch");
  if (!charge.payment_intent || !charge.customer) return;
  const intentId = resource(charge.payment_intent, "pi");
  const customerId = resource(charge.customer, "cus");
  const payments = await stripe.request(context,
    `invoice_payments?payment[type]=payment_intent&payment[payment_intent]=${intentId}&status=paid&limit=2`);
  requireThat(Array.isArray(payments.data) && payments.has_more === false, "refund_invoice_payments_incomplete");
  if (payments.data.length === 0) return;
  requireThat(payments.data.length === 1, "refund_invoice_ambiguous");
  const payment = row(payments.data[0]);
  const source = row(payment.payment);
  requireThat(payment.livemode === false && payment.status === "paid" &&
    source.type === "payment_intent" && source.payment_intent === intentId &&
    payment.amount_paid === charge.amount && payment.currency === charge.currency,
  "refund_payment_mismatch");
  const invoiceId = resource(payment.invoice, "in");
  const invoice = await stripe.request(context, `invoices/${invoiceId}`);
  requireThat(invoice.id === invoiceId && invoice.livemode === false &&
    invoice.customer === customerId && invoice.currency === charge.currency &&
    invoice.status === "paid" && invoice.amount_paid === charge.amount,
  "refund_invoice_mismatch");
  const parent = invoice.parent as Record<string, unknown> | null;
  if (!parent?.subscription_details) return;
  const subscriptionId = resource(row(parent.subscription_details).subscription, "sub");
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
