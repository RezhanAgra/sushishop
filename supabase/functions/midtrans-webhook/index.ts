// Receives Midtrans payment notifications and updates the order status.
// Deploy with --no-verify-jwt (Midtrans does not send a Supabase token) and
// set this URL as "Payment Notification URL" in the Midtrans dashboard.
import { createClient } from "jsr:@supabase/supabase-js@2";
import { json, serverKey } from "../_shared/midtrans.ts";

async function sha512Hex(text: string): Promise<string> {
  const digest = await crypto.subtle.digest(
    "SHA-512",
    new TextEncoder().encode(text),
  );
  return Array.from(new Uint8Array(digest))
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);
  if (!serverKey) return json({ error: "Payment is not configured" }, 500);

  const n = await req.json().catch(() => null);
  if (!n?.order_id || !n?.signature_key) return json({ error: "Bad request" }, 400);

  // Reject anything not signed with our server key.
  const expected = await sha512Hex(
    `${n.order_id}${n.status_code}${n.gross_amount}${serverKey}`,
  );
  if (expected !== n.signature_key) return json({ error: "Invalid signature" }, 401);

  const status = n.transaction_status as string;
  let newStatus: string | null = null;
  if (status === "settlement" || (status === "capture" && n.fraud_status === "accept")) {
    newStatus = "processing";
  } else if (status === "deny" || status === "cancel" || status === "expire") {
    newStatus = "cancelled";
  }
  if (!newStatus) return json({ ok: true }); // e.g. still pending

  const admin = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  );

  const { data: order } = await admin
    .from("orders")
    .select("total")
    .eq("id", n.order_id)
    .maybeSingle();
  if (!order) return json({ error: "Unknown order" }, 404);
  if (Math.round(Number(n.gross_amount)) !== order.total) {
    console.error("Amount mismatch", n.order_id, n.gross_amount, order.total);
    return json({ error: "Amount mismatch" }, 400);
  }

  // Only move orders that are still waiting; never undo later progress.
  await admin
    .from("orders")
    .update({ status: newStatus })
    .eq("id", n.order_id)
    .eq("status", "pending_payment");

  return json({ ok: true });
});
