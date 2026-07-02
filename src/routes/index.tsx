import { createFileRoute, Link } from "@tanstack/react-router";
import heroOcean from "@/assets/hero-ocean.jpg";
import { Footer } from "@/components/Footer";
import { PearlLogo } from "@/components/PearlLogo";
import { Button } from "@/components/ui/button";
import {
  Waves,
  ShieldCheck,
  Sparkles,
  TrendingUp,
  Users,
  Wallet,
} from "lucide-react";

export const Route = createFileRoute("/")({
  component: Landing,
});

const pulseras = [
  { name: "Arena", color: "var(--arena)", desc: "Nivel de bienvenida" },
  { name: "Playa", color: "var(--playa)", desc: "Primeros afiliados" },
  { name: "Mar", color: "var(--mar)", desc: "Equipo consolidado" },
  { name: "Estrella", color: "var(--estrella)", desc: "Líder emergente" },
  { name: "Sol", color: "var(--sol)", desc: "Referente del sistema" },
  { name: "Perla", color: "var(--perla)", desc: "Élite Ventapps" },
];

function Landing() {
  return (
    <div className="min-h-screen bg-background">
      <header className="sticky top-0 z-40 backdrop-blur-lg bg-background/70 border-b">
        <div className="container mx-auto flex h-16 items-center justify-between px-6">
          <Link to="/" className="group flex items-center gap-3">
            <PearlLogo size={36} />
            <span className="text-lg font-bold tracking-tight">Ventapps</span>
          </Link>
          <nav className="hidden md:flex items-center gap-8 text-sm font-medium text-muted-foreground">
            <a href="#pulseras" className="hover:text-foreground">Pulseras</a>
            <a href="#como-funciona" className="hover:text-foreground">Cómo funciona</a>
            <a href="#roles" className="hover:text-foreground">Roles</a>
          </nav>
          <div className="flex items-center gap-3">
            <Link to="/auth">
              <Button variant="ghost" size="sm">Iniciar sesión</Button>
            </Link>
            <Link to="/auth">
              <Button size="sm" className="gradient-ocean text-primary-foreground shadow-ocean">
                Empezar
              </Button>
            </Link>
          </div>
        </div>
      </header>

      <section className="relative overflow-hidden">
        <div
          className="absolute inset-0 -z-10"
          style={{
            backgroundImage: `linear-gradient(180deg, oklch(0 0 0 / 0.75), oklch(0 0 0 / 0.95)), url(${heroOcean})`,
            backgroundSize: "cover",
            backgroundPosition: "center",
          }}
        />
        <div className="container mx-auto px-6 py-24 md:py-32 max-w-5xl text-center">
          <span className="inline-flex items-center gap-2 rounded-full border border-vzla-yellow/50 bg-vzla-yellow/10 px-4 py-1.5 text-xs font-semibold uppercase tracking-wider text-vzla-yellow">
            <Waves className="h-3.5 w-3.5" /> MLM legal · Producto real · No Ponzi
          </span>
          <h1 className="mt-6 text-5xl md:text-7xl font-extrabold tracking-tight text-vzla-white">
            Vende, refiere y{" "}
            <span className="text-gradient-tricolor">sube al océano</span>
          </h1>
          <p className="mt-6 text-lg md:text-xl text-vzla-white/80 max-w-2xl mx-auto">
            La plataforma de marketing multinivel que gestiona por ti las
            comisiones, los rangos y los pagos. Gana{" "}
            <strong className="text-vzla-yellow">Pulseras Oceánicas</strong> que reconocen tu crecimiento real.
          </p>
          <div className="mt-10 flex flex-wrap justify-center gap-4">
            <Link to="/auth">
              <Button size="lg" className="gradient-tricolor text-vzla-white shadow-ocean text-base font-bold">
                Conviértete en vendedor
              </Button>
            </Link>
            <a href="#pulseras">
              <Button size="lg" variant="outline" className="text-base border-vzla-yellow text-vzla-yellow hover:bg-vzla-yellow/10">
                Ver pulseras
              </Button>
            </a>
          </div>
        </div>
      </section>


      <section id="pulseras" className="container mx-auto px-6 py-24">
        <div className="text-center max-w-2xl mx-auto mb-14">
          <h2 className="text-4xl md:text-5xl font-bold tracking-tight text-vzla-white">
            Sistema de <span className="text-gradient-tricolor">Pulseras Oceánicas</span>
          </h2>
          <p className="mt-4 text-vzla-white/70 text-lg">
            Seis rangos inspirados en el mar. Cada pulsera desbloquea mayores
            comisiones y bonos por volumen de equipo.
          </p>
        </div>
        <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
          {pulseras.map((p, i) => {
            const accents = ["text-vzla-yellow", "text-vzla-blue", "text-vzla-red", "text-vzla-green", "text-vzla-yellow", "text-vzla-white"];
            return (
              <div
                key={p.name}
                className="group relative rounded-2xl border border-vzla-white/10 bg-card p-8 shadow-sm transition hover:shadow-ocean hover:-translate-y-1"
              >
                <div
                  className="mx-auto h-24 w-24 rounded-full ring-4 ring-background shadow-lg transition group-hover:scale-110"
                  style={{
                    background: `radial-gradient(circle at 30% 30%, oklch(1 0 0 / 0.7), ${p.color})`,
                  }}
                />
                <div className="mt-6 text-center">
                  <div className={`text-xs font-semibold uppercase tracking-widest ${accents[i]}`}>
                    Nivel {i + 1}
                  </div>
                  <div className="mt-1 text-2xl font-bold text-vzla-white">Pulsera {p.name}</div>
                  <p className="mt-2 text-sm text-vzla-white/60">{p.desc}</p>
                </div>
              </div>
            );
          })}
        </div>
      </section>

      <section id="como-funciona" className="bg-muted/40 py-24">
        <div className="container mx-auto px-6">
          <div className="text-center max-w-2xl mx-auto mb-14">
            <h2 className="text-4xl md:text-5xl font-bold tracking-tight text-vzla-white">Cómo funciona</h2>
            <p className="mt-4 text-vzla-white/70 text-lg">
              Un sistema transparente y 100% automatizado.
            </p>
          </div>
          <div className="grid gap-8 md:grid-cols-3">
            {[
              { icon: ShieldCheck, title: "Producto real", text: "Cada comisión se paga sobre una venta verificada. Nada de dinero fantasma.", color: "text-vzla-yellow", bg: "bg-vzla-yellow/15" },
              { icon: TrendingUp, title: "Hasta 7 niveles", text: "Recibe comisión por tus ventas directas y por las ventas de tu red descendente.", color: "text-vzla-blue", bg: "bg-vzla-blue/20" },
              { icon: Wallet, title: "Pagos automáticos", text: "Registra tu cuenta bancaria y recibe tus pagos programados sin trámites manuales.", color: "text-vzla-red", bg: "bg-vzla-red/15" },
            ].map((f) => (
              <div key={f.title} className="rounded-2xl border border-vzla-white/10 bg-card p-8 shadow-sm">
                <div className={`inline-flex h-12 w-12 items-center justify-center rounded-xl ${f.bg} ${f.color} shadow-ocean`}>
                  <f.icon className="h-6 w-6" />
                </div>
                <h3 className={`mt-5 text-xl font-bold ${f.color}`}>{f.title}</h3>
                <p className="mt-2 text-vzla-white/70">{f.text}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      <section id="roles" className="container mx-auto px-6 py-24">
        <div className="text-center max-w-2xl mx-auto mb-14">
          <h2 className="text-4xl md:text-5xl font-bold tracking-tight text-vzla-white">Un rol para cada aliado</h2>
        </div>
        <div className="grid gap-6 md:grid-cols-4">
          {[
            { icon: Users, t: "Comprador", d: "Compra con confianza y convierte tu cuenta en vendedor cuando quieras.", c: "text-vzla-yellow" },
            { icon: Sparkles, t: "Vendedor", d: "Link de referido, árbol de equipo y progreso de pulseras en vivo.", c: "text-vzla-blue" },
            { icon: TrendingUp, t: "Proveedor", d: "Sube productos y recibe cobros automáticos por cada venta.", c: "text-vzla-green" },
            { icon: ShieldCheck, t: "Administrador", d: "Panel completo: pagos masivos, ascensos y reportes.", c: "text-vzla-red" },
          ].map((r) => (
            <div key={r.t} className="rounded-2xl border border-vzla-white/10 p-6 bg-gradient-to-br from-card to-muted/30">
              <r.icon className={`h-8 w-8 ${r.c}`} />
              <div className={`mt-4 font-bold text-lg ${r.c}`}>{r.t}</div>
              <p className="mt-1 text-sm text-vzla-white/70">{r.d}</p>
            </div>
          ))}
        </div>
      </section>

      <section className="container mx-auto px-6 pb-24">
        <div className="rounded-3xl gradient-tricolor p-12 md:p-16 text-center shadow-ocean">
          <h2 className="text-3xl md:text-5xl font-bold text-vzla-white drop-shadow-lg">
            Comienza en tu Pulsera Arena hoy
          </h2>
          <p className="mt-4 text-vzla-white/90 text-lg max-w-xl mx-auto">
            Regístrate gratis y obtén tu link de referido único en menos de un minuto.
          </p>
          <Link to="/auth">
            <Button size="lg" className="mt-8 text-base bg-vzla-white text-vzla-blue hover:bg-vzla-yellow font-bold">
              Crear cuenta gratis
            </Button>
          </Link>
        </div>
      </section>


      <Footer />
    </div>
  );
}
