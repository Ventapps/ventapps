import { createFileRoute, Link, useNavigate } from "@tanstack/react-router";
import { useQuery } from "@tanstack/react-query";
import { supabase } from "@/integrations/supabase/client";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { PearlLogo } from "@/components/PearlLogo";
import { Footer } from "@/components/Footer";
import { CheckCircle2, Circle, Coins, Users, Wallet, Copy, LogOut } from "lucide-react";
import { toast } from "sonner";

export const Route = createFileRoute("/_authenticated/dashboard")({
  head: () => ({ meta: [{ title: "Panel — Ventapps" }] }),
  component: Dashboard,
});

// Progreso del proyecto (visible al iniciar sesión — modo ahorro)
const PROGRESS = {
  done: [
    "Fase 1: Landing Ocean + Logo Perla + Footer PCVEN",
    "Fase 2: Base de datos MLM (7 tablas + RLS + árbol 7 niveles)",
    "Fase 3a: Autenticación + Panel de usuario",
  ],
  pending: [
    "Fase 3b: Motor de comisiones automáticas (trigger 7 niveles)",
    "Fase 4: Paneles por rol (Admin, Vendedor, Proveedor, Tienda)",
    "Fase 5: Pagos (Stripe + Banca Local)",
    "Fase 6: KYC UI + Notificaciones + Pulido final",
  ],
  nextStep: "Fase 3b — Motor de comisiones",
  nextEstimate: "Muy bajo (1 migración + 1 archivo)",
};

function Dashboard() {
  const navigate = useNavigate();
  const { user } = Route.useRouteContext();

  const { data: profile } = useQuery({
    queryKey: ["profile", user.id],
    queryFn: async () => {
      const { data, error } = await supabase
        .from("profiles")
        .select("*, bracelets(*)")
        .eq("id", user.id)
        .maybeSingle();
      if (error) throw error;
      return data;
    },
  });

  const { data: stats } = useQuery({
    queryKey: ["dashboard-stats", user.id],
    queryFn: async () => {
      const [refs, comms] = await Promise.all([
        supabase.from("referrals").select("depth", { count: "exact" }).eq("ancestor_id", user.id),
        supabase.from("commissions").select("amount_usd, status").eq("beneficiary_id", user.id),
      ]);
      const total = (comms.data ?? []).reduce((s, c) => s + Number(c.amount_usd), 0);
      const pending = (comms.data ?? []).filter(c => c.status === "pendiente").reduce((s, c) => s + Number(c.amount_usd), 0);
      return { network: refs.count ?? 0, totalCommissions: total, pendingCommissions: pending };
    },
  });

  const handleSignOut = async () => {
    await supabase.auth.signOut();
    navigate({ to: "/auth", replace: true });
  };

  const copyRefCode = () => {
    if (!profile?.referral_code) return;
    navigator.clipboard.writeText(profile.referral_code);
    toast.success("Código copiado");
  };

  return (
    <div className="min-h-screen bg-background flex flex-col">
      <header className="border-b bg-card/50 backdrop-blur">
        <div className="container mx-auto px-4 py-4 flex items-center justify-between">
          <Link to="/" className="flex items-center gap-3">
            <PearlLogo size={36} />
            <span className="font-bold text-lg">Ventapps</span>
          </Link>
          <Button variant="ghost" size="sm" onClick={handleSignOut}>
            <LogOut className="w-4 h-4 mr-2" /> Salir
          </Button>
        </div>
      </header>

      <main className="flex-1 container mx-auto px-4 py-8 space-y-8">
        <div>
          <h1 className="text-3xl font-bold">Hola, {profile?.full_name ?? "explorador"} 👋</h1>
          <p className="text-muted-foreground">Este es tu panel Ventapps.</p>
        </div>

        {/* Métricas principales */}
        <div className="grid gap-4 md:grid-cols-3">
          <Card>
            <CardHeader className="pb-2">
              <CardDescription className="flex items-center gap-2"><Coins className="w-4 h-4"/>Pulsera actual</CardDescription>
            </CardHeader>
            <CardContent>
              <div className="text-2xl font-bold">{profile?.bracelets?.name ?? "Arena"}</div>
              <Badge variant="secondary" className="mt-1">Nivel {profile?.current_bracelet_id ?? 1} / 6</Badge>
            </CardContent>
          </Card>
          <Card>
            <CardHeader className="pb-2">
              <CardDescription className="flex items-center gap-2"><Users className="w-4 h-4"/>Mi red</CardDescription>
            </CardHeader>
            <CardContent>
              <div className="text-2xl font-bold">{stats?.network ?? 0}</div>
              <p className="text-xs text-muted-foreground">personas en tus 7 niveles</p>
            </CardContent>
          </Card>
          <Card>
            <CardHeader className="pb-2">
              <CardDescription className="flex items-center gap-2"><Wallet className="w-4 h-4"/>Comisiones</CardDescription>
            </CardHeader>
            <CardContent>
              <div className="text-2xl font-bold">${(stats?.totalCommissions ?? 0).toFixed(2)}</div>
              <p className="text-xs text-muted-foreground">${(stats?.pendingCommissions ?? 0).toFixed(2)} pendientes</p>
            </CardContent>
          </Card>
        </div>

        {/* Código de patrocinio */}
        <Card>
          <CardHeader>
            <CardTitle>Tu código de patrocinio</CardTitle>
            <CardDescription>Compártelo para hacer crecer tu red y ganar comisiones hasta 7 niveles.</CardDescription>
          </CardHeader>
          <CardContent>
            <div className="flex items-center gap-2">
              <code className="flex-1 px-4 py-3 rounded-md bg-secondary font-mono text-lg tracking-wider">
                {profile?.referral_code ?? "…"}
              </code>
              <Button variant="outline" onClick={copyRefCode}><Copy className="w-4 h-4 mr-2"/>Copiar</Button>
            </div>
          </CardContent>
        </Card>

        {/* Reporte de sesión (modo ahorro) */}
        <Card className="border-primary/20 bg-primary/5">
          <CardHeader>
            <CardTitle className="flex items-center gap-2">🚀 Estado del desarrollo</CardTitle>
            <CardDescription>Actualizado en cada sesión — prioridad: <strong>modo ahorro de créditos</strong>.</CardDescription>
          </CardHeader>
          <CardContent className="space-y-6">
            <div>
              <h3 className="font-semibold mb-2 text-sm uppercase text-muted-foreground">Hecho</h3>
              <ul className="space-y-1">
                {PROGRESS.done.map(item => (
                  <li key={item} className="flex items-start gap-2 text-sm">
                    <CheckCircle2 className="w-4 h-4 text-primary shrink-0 mt-0.5"/>{item}
                  </li>
                ))}
              </ul>
            </div>
            <div>
              <h3 className="font-semibold mb-2 text-sm uppercase text-muted-foreground">Pendiente</h3>
              <ul className="space-y-1">
                {PROGRESS.pending.map(item => (
                  <li key={item} className="flex items-start gap-2 text-sm">
                    <Circle className="w-4 h-4 text-muted-foreground shrink-0 mt-0.5"/>{item}
                  </li>
                ))}
              </ul>
            </div>
            <div className="rounded-md border border-primary/30 bg-background/60 p-4">
              <p className="text-sm"><strong>Siguiente paso sugerido:</strong> {PROGRESS.nextStep}</p>
              <p className="text-sm text-muted-foreground mt-1"><strong>Crédito estimado:</strong> {PROGRESS.nextEstimate}</p>
            </div>
          </CardContent>
        </Card>
      </main>

      <Footer />
    </div>
  );
}
