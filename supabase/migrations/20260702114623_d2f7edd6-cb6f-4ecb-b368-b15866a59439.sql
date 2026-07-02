
-- 1. FIX fake_purchase_commissions
-- Restrict INSERT policy so clients can only create pending purchases
DROP POLICY IF EXISTS "Crear propias compras" ON public.purchases;
CREATE POLICY "Crear propias compras pendientes"
ON public.purchases
FOR INSERT
TO authenticated
WITH CHECK (
  auth.uid() = buyer_id
  AND status = 'pendiente'
  AND paid_at IS NULL
  AND payment_reference IS NULL
);

-- Prevent buyers from updating status/amount/bracelet on their own rows.
-- Only service_role (edge functions/webhooks) or admins may transition to 'pagada'.
DROP POLICY IF EXISTS "Actualizar propias compras" ON public.purchases;
DROP POLICY IF EXISTS "Admins gestionan compras" ON public.purchases;
CREATE POLICY "Admins gestionan compras"
ON public.purchases
FOR ALL
TO authenticated
USING (public.has_role(auth.uid(), 'admin'))
WITH CHECK (public.has_role(auth.uid(), 'admin'));

-- Harden the commission engine: validate amount against canonical price
CREATE OR REPLACE FUNCTION public.distribute_commissions()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
DECLARE
  r RECORD;
  v_amount NUMERIC(10,2);
  v_buyer_bracelet INTEGER;
  v_canonical_price NUMERIC(10,2);
BEGIN
  IF NEW.status <> 'pagada' THEN RETURN NEW; END IF;
  IF TG_OP = 'UPDATE' AND OLD.status = 'pagada' THEN RETURN NEW; END IF;

  -- Enforce canonical price from bracelets table (client cannot forge amount)
  SELECT price_usd INTO v_canonical_price FROM public.bracelets WHERE id = NEW.bracelet_id;
  IF v_canonical_price IS NULL THEN
    RAISE EXCEPTION 'Pulsera inválida: %', NEW.bracelet_id;
  END IF;
  IF NEW.amount_usd <> v_canonical_price THEN
    RAISE EXCEPTION 'Monto no coincide con precio oficial de la pulsera (esperado %, recibido %)', v_canonical_price, NEW.amount_usd;
  END IF;

  IF EXISTS (SELECT 1 FROM public.commissions WHERE purchase_id = NEW.id) THEN
    RETURN NEW;
  END IF;

  SELECT current_bracelet_id INTO v_buyer_bracelet FROM public.profiles WHERE id = NEW.buyer_id;
  IF v_buyer_bracelet IS NULL OR NEW.bracelet_id > v_buyer_bracelet THEN
    UPDATE public.profiles SET current_bracelet_id = NEW.bracelet_id WHERE id = NEW.buyer_id;
  END IF;

  FOR r IN
    SELECT ref.ancestor_id, ref.depth, cl.percentage, cl.min_bracelet_id
    FROM public.referrals ref
    JOIN public.commission_levels cl ON cl.level = ref.depth
    WHERE ref.descendant_id = NEW.buyer_id AND ref.depth BETWEEN 1 AND 7
  LOOP
    IF EXISTS (
      SELECT 1 FROM public.profiles p
      WHERE p.id = r.ancestor_id
        AND COALESCE(p.current_bracelet_id, 0) >= r.min_bracelet_id
    ) THEN
      v_amount := ROUND(NEW.amount_usd * r.percentage / 100.0, 2);
      INSERT INTO public.commissions (purchase_id, beneficiary_id, level, percentage, amount_usd, status)
      VALUES (NEW.id, r.ancestor_id, r.depth, r.percentage, v_amount, 'pendiente');
    END IF;
  END LOOP;

  IF NEW.paid_at IS NULL THEN NEW.paid_at := now(); END IF;
  RETURN NEW;
END;
$function$;

-- 2. FIX profiles_authenticated_full_exposure
-- Remove the overly broad SELECT policy; users see only their own row, admins see all.
DROP POLICY IF EXISTS "Perfiles visibles autenticados" ON public.profiles;
DROP POLICY IF EXISTS "Ver propio perfil" ON public.profiles;
DROP POLICY IF EXISTS "Admins ven todos los perfiles" ON public.profiles;

CREATE POLICY "Ver propio perfil"
ON public.profiles
FOR SELECT
TO authenticated
USING (auth.uid() = id);

CREATE POLICY "Admins ven todos los perfiles"
ON public.profiles
FOR SELECT
TO authenticated
USING (public.has_role(auth.uid(), 'admin'));

-- 3. FIX SUPA_authenticated_security_definer_function_executable
-- Revoke EXECUTE on SECURITY DEFINER functions that should only be invoked by Postgres
-- (triggers) or by the service role. has_role stays executable because RLS policies call it.
REVOKE EXECUTE ON FUNCTION public.handle_new_user() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.distribute_commissions() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.update_updated_at_column() FROM PUBLIC, anon, authenticated;
