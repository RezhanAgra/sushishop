// Creates (or reuses) a Midtrans Snap payment page for one of the caller's
// orders and returns its redirect_url. Called by the app after place_order.
import { createClient } from "jsr:@supabase/supabase-js@2";
import { json, serverKey, snapUrl } from "../_shared/midtrans.ts";

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);
  if (!serverKey) return json({ error: "Payment is not configured" }, 500);

  const { order_id } = await req.json().catch(() => ({}));
  if (typeof order_id !== "string") {
    return json({ error: "order_id is required" }, 400);
  }

  // Read the order as the caller, so row-level security proves ownership.
  const asUser = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_ANON_KEY")!,
    { global: { headers: { Authorization: req.headers.get("Authorization")! } } },
  );
  const { data: order, error } = await asUser
    .from("orders")
    .select("id, total, status, payment_method, customer_name, phone, midtrans_redirect_url")
    .eq("id", order_id)
    .maybeSingle();

  if (error || !order) return json({ error: "Order not found" }, 404);
  if (order.payment_method !== "midtrans") {
    return json({ error: "This order is not paid online" }, 400);
  }
  if (order.status !== "pending_payment") {
    return json({ error: "This order no longer needs payment" }, 400);
  }
  // Midtrans rejects a second transaction with the same order_id.
  if (order.midtrans_redirect_url) {
    return json({ redirect_url: order.midtrans_redirect_url });
  }

  const midtransRes = await fetch(snapUrl, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Accept: "application/json",
      Authorization: "Basic " + btoa(serverKey + ":"),
    },
    body: JSON.stringify({
      transaction_details: { order_id: order.id, gross_amount: order.total },
      customer_details: { first_name: order.customer_name, phone: order.phone },
    }),
  });
  const snap = await midtransRes.json();
  if (!midtransRes.ok || !snap.redirect_url) {
    console.error("Midtrans error", midtransRes.status, snap);
    return json({ error: "Could not start payment, please try again" }, 502);
  }

  const admin = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  );
  await admin
    .from("orders")
    .update({ midtrans_redirect_url: snap.redirect_url })
    .eq("id", order.id);

  return json({ redirect_url: snap.redirect_url });
});
