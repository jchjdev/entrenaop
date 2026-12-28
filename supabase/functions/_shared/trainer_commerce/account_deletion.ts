import type { Context } from "./model.ts";
import { requireThat } from "./model.ts";
import { StripeSandboxCheckout } from "./stripe_sandbox.ts";
import { row } from "./platform_checkout.ts";

export type DeletionBillingOrder = {
  order_id: string;
  customer_id: string;
  subscription_id: string | null;
  session_id: string | null;
  account_id: string;
};

const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const validSubscription = (value: unknown): value is string =>
  typeof value === "string" && /^sub_[A-Za-z0-9]+$/.test(value);

// Los identificadores proceden exclusivamente de la cola de eliminación,
// pero se verifica también la vinculación canónica antes de modificar Stripe.
export async function stopDeletionRenewal(
  stripe: StripeSandboxCheckout,
  owner: string,
  order: DeletionBillingOrder,
): Promise<void> {
  requireThat(uuid.test(owner) && uuid.test(order.order_id) &&
    /^cus_[A-Za-z0-9]+$/.test(order.customer_id) &&
    (order.session_id === null || /^cs_test_[A-Za-z0-9]+$/.test(order.session_id)) &&
    (order.subscription_id === null || validSubscription(order.subscription_id)) &&
    (order.session_id !== null || order.subscription_id !== null), "deletion_billing_binding_invalid");
  const context: Context = {
    provider: "stripe", environment: { mode: "sandbox", namespace: "entrenaop-dev" },
    circuit: "platform_access", accountId: order.account_id, sellerId: order.account_id,
    buyerId: owner, contractId: order.order_id,
  };
  function verify(value: Record<string, unknown>, expectedId: string, object: string) {
    const metadata = row(value.metadata);
    requireThat(value.id === expectedId && value.object === object && value.livemode === false &&
      value.customer === order.customer_id && metadata.eop_order === order.order_id &&
      metadata.eop_contract === order.order_id && metadata.eop_buyer === owner &&
      metadata.eop_seller === order.account_id && metadata.eop_circuit === "platform_access" &&
      metadata.eop_namespace === "entrenaop-dev", "deletion_billing_scope_mismatch");
  }
  const merchant = await stripe.request(context, "account");
  requireThat(merchant.id === order.account_id, "deletion_billing_scope_mismatch");
  let subscriptionId = order.subscription_id;
  if (!subscriptionId && order.session_id) {
    const path = `checkout/sessions/${order.session_id}`;
    let session = await stripe.request(context, path);
    verify(session, order.session_id, "checkout.session");
    requireThat(session.mode === "subscription" && session.client_reference_id === order.order_id,
      "deletion_billing_scope_mismatch");
    if (session.status === "open") {
      // Puede completarse durante la petición. Una respuesta incierta se
      // vuelve a consultar en el siguiente intento con el mismo identificador.
      session = await stripe.request(context, `${path}/expire`, new URLSearchParams(), `deletion-expire-${order.order_id}`);
      verify(session, order.session_id, "checkout.session");
    }
    if (session.status === "expired" && session.subscription === null) return;
    requireThat(session.status === "complete" && validSubscription(session.subscription), "deletion_billing_reconciliation_required");
    subscriptionId = session.subscription;
  }
  requireThat(validSubscription(subscriptionId), "deletion_billing_binding_invalid");
  const path = `subscriptions/${subscriptionId}`;
  let subscription = await stripe.request(context, path);
  verify(subscription, subscriptionId, "subscription");
  if (["canceled", "incomplete_expired"].includes(String(subscription.status))) return;
  requireThat(
    ["active", "trialing", "past_due", "unpaid", "paused", "incomplete"].includes(String(subscription.status)),
    "deletion_billing_reconciliation_required");
  const cancellation = new URLSearchParams({ invoice_now: "false", prorate: "false" });
  if (subscription.schedule !== null) {
    const scheduleId = subscription.schedule;
    requireThat(typeof scheduleId === "string" && /^sub_sched_[A-Za-z0-9]+$/.test(scheduleId),
      "deletion_billing_reconciliation_required");
    const schedulePath = `subscription_schedules/${scheduleId}`;
    const schedule = await stripe.request(context, schedulePath);
    requireThat(schedule.id === scheduleId && schedule.object === "subscription_schedule" &&
      schedule.livemode === false && schedule.customer === order.customer_id &&
      schedule.subscription === subscriptionId && schedule.status === "active", "deletion_billing_scope_mismatch");
    // Cancelar el plan programado termina también su suscripción vinculada.
    // Los dos parámetros son explícitos: en este endpoint por defecto son true.
    const stopped = await stripe.request(context, `${schedulePath}/cancel`, cancellation, `deletion-schedule-${order.order_id}`);
    requireThat(stopped.id === scheduleId && stopped.object === "subscription_schedule" &&
      stopped.livemode === false && stopped.customer === order.customer_id && stopped.status === "canceled",
      "deletion_renewal_not_stopped");
    subscription = await stripe.request(context, path);
    verify(subscription, subscriptionId, "subscription");
    requireThat(subscription.status === "canceled", "deletion_renewal_not_stopped");
    return;
  }
  // La eliminación termina el servicio. Una cancelación definitiva evita
  // que una sesión del portal abierta previamente reactive la renovación.
  subscription = await stripe.request(context, path, cancellation, undefined, "DELETE");
  verify(subscription, subscriptionId, "subscription");
  requireThat(subscription.status === "canceled", "deletion_renewal_not_stopped");
}
