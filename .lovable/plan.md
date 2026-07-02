> Nota: este es un sistema muy grande (MLM legal con 4 roles, comisiones multinivel, pulseras, pagos, KYC, árbol genealógico). Lo entrego por **fases** para poder validar cada bloque antes de seguir. Intentar generar todo en un solo paso lleva a código frágil y difícil de auditar.

## Fase 0 — Confirmaciones antes de empezar

Necesito que confirmes 3 cosas cortas para no construir dos veces:

1. **Backend**: activo **Lovable Cloud** (Postgres + Auth + Storage + Functions gestionado). ¿OK?
2. **Pagos**: propongo empezar con **Stripe Connect** integrado por Lovable (payouts a vendedores + split a proveedores). Banco de Venezuela / transferencias locales quedan como **fase 2** vía registro manual + comprobante, porque no hay API pública estándar. ¿OK?
3. **Idioma UI**: español (Venezuela). Moneda por defecto **USD** con símbolo configurable. ¿OK?

## Fase 1 — Fundaciones (esta iteración si apruebas)

- Diseño visual "Ocean Premium": tokens en `src/styles.css` (azules profundos, turquesa, arena, perla, dorado sol). Tipografía moderna sans. Mobile-first.
- Estructura de rutas TanStack:
  - Públicas: `/`, `/tienda`, `/producto/$id`, `/auth`, `/registro-vendedor`, `/r/$refCode` (link de referido)
  - `_authenticated/`: `/dashboard` (redirige según rol), `/carrito`, `/checkout`, `/mi-cuenta`
  - `_authenticated/vendedor/*`: dashboard, equipo (árbol), comisiones, pulseras, banco
  - `_authenticated/proveedor/*`: productos, ventas, cobros
  - `_authenticated/admin/*`: usuarios, pulseras, pagos masivos, avisos, reportes, proveedores
- Footer global: `© 1997-2026 PCVEN, C.A. Todos los derechos reservados. Desarrollado por ING. CARLOS VÁSQUEZ.`

## Fase 2 — Base de datos + Auth + Roles

Esquema (Postgres, con RLS y `user_roles` separado por seguridad):

```text
profiles(id, full_name, avatar_url, sponsor_id, ref_code, pulsera,
         ventas_personales, volumen_equipo, afiliados_activos,
         cuenta_bancaria jsonb, kyc_estado, activo)
user_roles(user_id, role)  -- enum: admin, vendedor, comprador, proveedor
proveedores(id, user_id, nombre_comercial, fee_plataforma_pct)
productos(id, proveedor_id, nombre, descripcion, precio, stock, imagen_url, activo)
ventas(id, comprador_id, vendedor_directo_id, total, estado, created_at)
venta_items(id, venta_id, producto_id, cantidad, precio_unit, proveedor_id)
comisiones(id, venta_id, receptor_id, monto, nivel, tipo, pagado, pago_id)
pagos(id, receptor_id, monto_total, estado, metodo, referencia, created_at)
avisos(id, titulo, contenido, segmentos text[], created_at)
config_comisiones(id, comision_directa, niveles jsonb, bono_pulsera jsonb)  -- singleton
```

- Función `has_role(uid, role)` SECURITY DEFINER.
- Trigger `handle_new_user` crea profile + `ref_code` + rol `comprador` por defecto.
- Trigger `on_venta_confirmada` invoca server function de comisiones.

## Fase 3 — Lógica de comisiones y pulseras

- Server function `calcularComisiones(ventaId)`: sube por cadena `sponsor_id` hasta 7 niveles, aplica `config_comisiones` (editable por admin), suma bono por pulsera del sponsor, inserta filas en `comisiones`, recalcula métricas.
- Función `verificarAscenso(userId)` que marca "elegible" para ascenso; el admin confirma manualmente (regla del negocio).

## Fase 4 — Interfaces por rol

- **Tienda pública + carrito + checkout** (Stripe). Captura `ref_code` desde `/r/$refCode` en cookie/localStorage y lo asocia como `vendedor_directo_id` en la venta.
- **Vendedor**: dashboard con métricas, progreso a siguiente pulsera (con visual de pulseras oceánicas), árbol genealógico (react-d3-tree o custom), link de referido copiable, historial de comisiones, formulario de cuenta bancaria + KYC.
- **Comprador**: historial de compras + botón "Conviértete en vendedor".
- **Proveedor**: alta/edición de productos, reporte de ventas, cobros pendientes.
- **Admin**: usuarios (filtros por rol/pulsera), ascensos de pulsera (con checklist de requisitos), pagos masivos (selección múltiple → payout Stripe), avisos segmentados, reportes globales, ranking.

## Fase 5 — Pagos

- Stripe Connect Express para vendedores y proveedores.
- Payouts masivos desde panel admin.
- Registro manual de transferencias locales (Banco de Venezuela) con carga de comprobante.

## Fase 6 — Pulido

- SEO, sitemap, robots.
- Notificaciones (toasts + centro de avisos).
- Documentación breve para el admin.

## Detalles técnicos (para tu referencia)

- Stack: TanStack Start + React 19 + Tailwind v4 + shadcn/ui + Lovable Cloud (Supabase gestionado).
- Server functions con `requireSupabaseAuth`; `supabaseAdmin` sólo dentro de handlers.
- RLS estricta: cada vendedor sólo ve su equipo y sus comisiones; admin ve todo vía `has_role`.
- Precio configurable por `config_comisiones` sin redeploy.

---

**Qué necesito de ti para arrancar:** responde a las 3 preguntas de la Fase 0 (o simplemente "sí a todo") y comienzo por Fase 1 + 2 en la próxima iteración.