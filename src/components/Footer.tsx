import { Link } from "@tanstack/react-router";

export function Footer() {
  return (
    <footer className="mt-24 border-t bg-primary text-primary-foreground">
      <div className="container mx-auto grid gap-8 px-6 py-12 md:grid-cols-4">
        <div className="md:col-span-2">
          <div className="flex items-center gap-2">
            <div className="h-9 w-9 rounded-full gradient-ocean shadow-glow" />
            <span className="text-xl font-bold tracking-tight">Ventapps</span>
          </div>
          <p className="mt-4 max-w-sm text-sm text-primary-foreground/70">
            Marketing multinivel legal basado en producto real. Sistema de
            Pulseras Oceánicas para reconocer a nuestros vendedores.
          </p>
        </div>
        <div>
          <h4 className="mb-3 text-sm font-semibold uppercase tracking-wider text-secondary">
            Plataforma
          </h4>
          <ul className="space-y-2 text-sm text-primary-foreground/70">
            <li><Link to="/tienda" className="hover:text-secondary">Tienda</Link></li>
            <li><Link to="/registro-vendedor" className="hover:text-secondary">Ser vendedor</Link></li>
            <li><Link to="/auth" className="hover:text-secondary">Iniciar sesión</Link></li>
          </ul>
        </div>
        <div>
          <h4 className="mb-3 text-sm font-semibold uppercase tracking-wider text-secondary">
            Legal
          </h4>
          <ul className="space-y-2 text-sm text-primary-foreground/70">
            <li>Términos y condiciones</li>
            <li>Política de privacidad</li>
            <li>Plan de compensación</li>
          </ul>
        </div>
      </div>
      <div className="border-t border-primary-foreground/10">
        <div className="container mx-auto px-6 py-5 text-center text-xs text-primary-foreground/60">
          © 1997-2026 PCVEN, C.A. Todos los derechos reservados. Desarrollado por ING. CARLOS VÁSQUEZ.
        </div>
      </div>
    </footer>
  );
}
