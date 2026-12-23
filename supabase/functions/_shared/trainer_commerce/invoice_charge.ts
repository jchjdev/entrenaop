import { requireThat } from "./model.ts";
import type { Context } from "./model.ts";
import { row } from "./platform_checkout.ts";
import type { StripeSandboxCheckout } from "./stripe_sandbox.ts";

export function resource(value: unknown, prefix: string): string {
  requireThat(typeof value === "string" &&
    new RegExp(`^${prefix}_[A-Za-z0-9]+$`).test(value), "invalid_adjustment_resource");
  return value;
}

// La factura, el cargo y el vínculo InvoicePayment acreditan el mismo pago.
export async function resolveInvoiceCharge(
  stripe: StripeSandboxCheckout,
  context: Context,
  chargeId: string,
) {
  const charge = await stripe.request(context, `charges/${resource(chargeId, "ch")}`);
  requireThat(charge.id === chargeId && charge.livemode === false, "payment_adjustment_scope_mismatch");
  if (!charge.payment_intent || !charge.customer) return null;
  const intentId = resource(charge.payment_intent, "pi");
  const customerId = resource(charge.customer, "cus");
  const payments = await stripe.request(context,
    `invoice_payments?payment[type]=payment_intent&payment[payment_intent]=${intentId}&status=paid&limit=2`);
  requireThat(Array.isArray(payments.data) && payments.has_more === false, "payment_adjustment_invoice_payments_incomplete");
  if (payments.data.length === 0) return null;
  requireThat(payments.data.length === 1, "payment_adjustment_invoice_ambiguous");
  const payment = row(payments.data[0]);
  const source = row(payment.payment);
  requireThat(payment.livemode === false && payment.status === "paid" &&
    source.type === "payment_intent" && source.payment_intent === intentId &&
    payment.amount_paid === charge.amount && payment.currency === charge.currency,
  "payment_adjustment_payment_mismatch");
  const invoiceId = resource(payment.invoice, "in");
  const invoice = await stripe.request(context, `invoices/${invoiceId}`);
  requireThat(invoice.id === invoiceId && invoice.livemode === false &&
    invoice.customer === customerId && invoice.currency === charge.currency &&
    invoice.status === "paid" && invoice.amount_paid === charge.amount,
  "payment_adjustment_invoice_mismatch");
  const parent = invoice.parent as Record<string, unknown> | null;
  if (!parent?.subscription_details) return null;
  const subscriptionId = resource(row(parent.subscription_details).subscription, "sub");
  requireThat(Number.isSafeInteger(charge.amount) && Number(charge.amount) > 0 &&
    charge.currency === "eur", "invalid_adjustment_amount");
  return { charge, intentId, customerId, invoiceId, invoice, subscriptionId };
}
