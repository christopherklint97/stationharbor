// Liveness probe for the container HEALTHCHECK and scripts/deploy.sh. No upstream calls: the
// Radio Browser directory being down must not mark the app unhealthy.
export const dynamic = "force-dynamic";

export function GET() {
  return Response.json({ ok: true }, { headers: { "Cache-Control": "no-store" } });
}
