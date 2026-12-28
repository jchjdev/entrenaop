import { handleAccountDeletionWorker } from "../_shared/account_deletion_worker.ts";
import { garminServerConfig } from "../_shared/garmin/config.ts";
import { ready, service } from "../_shared/garmin/http.ts";

Deno.serve((request) => handleAccountDeletionWorker(request, {
  url: Deno.env.get("SUPABASE_URL") ?? "",
  serviceKey: Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
  enabled: Deno.env.get("ACCOUNT_DELETION_WORKER_ENABLED") === "true",
  stripeKey: Deno.env.get("TRAINER_STRIPE_TEST_KEY"),
  revenuecatProjectId: Deno.env.get("ACCOUNT_DELETION_REVENUECAT_PROJECT_ID"),
  revenuecatDeletionKey: Deno.env.get("ACCOUNT_DELETION_REVENUECAT_V2_KEY"),
}, async (owner) => {
  const configuration = garminServerConfig();
  ready(configuration);
  await service(configuration, fetch).finishPendingDisconnect(owner);
}));
