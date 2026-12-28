import { test } from "node:test";
import assert from "node:assert/strict";
import { deleteExclusiveStoreCustomer } from "../_shared/revenuecat_account_deletion.ts";

const owner = "00000000-0000-4000-8000-000000000001";
const other = "00000000-0000-4000-8000-000000000002";
const anonymous = "$RCAnonymousID:0123456789abcdef0123456789abcdef";
const config = { projectId: "projFixture", secretKey: "sk_Fixture" };
const path = `/v2/projects/${config.projectId}/customers/${owner}`;
const customer = { object: "customer", id: owner, project_id: config.projectId };
const aliases = (ids: string[], next_page: string | null = null) => ({
  object: "list", items: ids.map(id => ({ object: "customer.alias", id, created_at: 1 })), next_page,
});

test("borra exclusivamente el cliente y confirma su ausencia sin recrearlo", async () => {
  let removed = false;
  let calls = 0;
  const fetcher: typeof fetch = async (input, init) => {
    calls++;
    const url = new URL(String(input));
    assert.equal(url.origin, "https://api.revenuecat.com");
    assert.equal((init?.headers as Record<string,string>).Authorization, `Bearer ${config.secretKey}`);
    if (url.pathname === `${path}/aliases`) return Response.json(aliases([owner, anonymous]));
    if (init?.method === "DELETE") {
      assert.equal(url.pathname, path);
      removed = true;
      return Response.json({ object: "customer", id: owner, deleted_at: 1 });
    }
    assert.equal(init?.method, "GET");
    return removed ? new Response(null, { status: 404 }) : Response.json(customer);
  };
  assert.equal(await deleteExclusiveStoreCustomer(owner, config, fetcher), "removed");
  assert.equal(calls, 4);
  assert.equal(await deleteExclusiveStoreCustomer(owner, config, fetcher), "removed");
  assert.equal(calls, 5);
});

test("un alias de otra cuenta en otra página impide eliminar sus compras", async () => {
  let calls = 0;
  const fetcher: typeof fetch = async (input, init) => {
    calls++;
    assert.equal(init?.method, "GET");
    const url = new URL(String(input));
    if (url.pathname === path) return Response.json(customer);
    if (url.searchParams.has("starting_after")) return Response.json(aliases([other]));
    return Response.json(aliases([anonymous, owner], `${path}/aliases?starting_after=${owner}`));
  };
  assert.equal(await deleteExclusiveStoreCustomer(owner, config, fetcher), "shared");
  assert.equal(calls, 3);
});

test("no confirma una eliminación asíncrona antes de su 404", async () => {
  const fetcher: typeof fetch = async (input, init) => {
    if (String(input).includes("/aliases")) return Response.json(aliases([owner]));
    if (init?.method === "DELETE") return Response.json({ object: "customer", id: owner, deleted_at: 1 });
    return Response.json(customer);
  };
  assert.equal(await deleteExclusiveStoreCustomer(owner, config, fetcher), "pending");
});

test("rechaza la paginación ajena y los proyectos inesperados antes de escribir", async () => {
  await assert.rejects(() => deleteExclusiveStoreCustomer(owner, config, async (input, init) => {
    assert.equal(init?.method, "GET");
    return String(input).includes("/aliases") ? Response.json(aliases([owner], "https://example.invalid/aliases")) : Response.json(customer);
  }));
  await assert.rejects(() => deleteExclusiveStoreCustomer(owner, config, async (_input, init) => {
    assert.equal(init?.method, "GET");
    return Response.json({ ...customer, project_id: "projOther" });
  }));
});
