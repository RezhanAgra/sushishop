// Shared Midtrans settings. Secrets are set with:
//   supabase secrets set MIDTRANS_SERVER_KEY=... MIDTRANS_IS_PRODUCTION=false
// The server key must never be shipped inside the mobile app.

export const serverKey = Deno.env.get("MIDTRANS_SERVER_KEY") ?? "";
export const isProduction = Deno.env.get("MIDTRANS_IS_PRODUCTION") === "true";

export const snapUrl = isProduction
  ? "https://app.midtrans.com/snap/v1/transactions"
  : "https://app.sandbox.midtrans.com/snap/v1/transactions";

export function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}
