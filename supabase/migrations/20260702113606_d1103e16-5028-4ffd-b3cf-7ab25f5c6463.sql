
-- Fase 3b: Motor de comisiones automáticas + ascenso de pulsera

-- Porcentajes por nivel (1-7) — configurables
CREATE TABLE IF NOT EXISTS public.commission_levels (
  level SMALLINT PRIMARY KEY CHECK (level BETWEEN 1 AND 7),
  percentage NUMERIC(5,2) NOT NULL,
  min_bracelet_id INTEGER NOT NULL REFERENCES public.bracelets(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
GRANT SELECT ON public.commission_levels TO authenticated, anon;
GRANT ALL ON public.commission_levels TO service_role;
ALTER TABLE public.commission_levels ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Niveles visibles para todos" ON public.commission_levels FOR SELECT USING (true);

INSERT INTO public.commission_levels (level, percentage, min_bracelet_id) VALUES
  (1, 10.00, 1),
  (2,  5.00, 2),
  (3,  3.00, 2),
  (4,  2.00, 3),
  (5,  2.00, 3),
  (6,  1.00, 4),
  (7,  1.00, 4)
ON CONFLICT (level) DO UPDATE SET percentage = EXCLUDED.percentage, min_bracelet_id = EXCLUDED.min_bracelet_id;

-- Función: distribuir comisiones cuando una compra pasa a 'pagada'
CREATE OR REPLACE FUNCTION public.distribute_commissions()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  r RECORD;
  v_amount NUMERIC(10,2);
  v_buyer_bracelet INTEGER;
BEGIN
  -- Solo cuando pasa a pagada
  IF NEW.status <> 'pagada' THEN RETURN NEW; END IF;
  IF TG_OP = 'UPDATE' AND OLD.status = 'pagada' THEN RETURN NEW; END IF;

  -- Evitar duplicados
  IF EXISTS (SELECT 1 FROM public.commissions WHERE purchase_id = NEW.id) THEN
    RETURN NEW;
  END IF;

  -- Ascenso automático de pulsera del comprador si compró una superior
  SELECT current_bracelet_id INTO v_buyer_bracelet FROM public.profiles WHERE id = NEW.buyer_id;
  IF v_buyer_bracelet IS NULL OR NEW.bracelet_id > v_buyer_bracelet THEN
    UPDATE public.profiles SET current_bracelet_id = NEW.bracelet_id WHERE id = NEW.buyer_id;
  END IF;

  -- Distribuir a los 7 niveles ascendentes
  FOR r IN
    SELECT ref.ancestor_id, ref.depth, cl.percentage, cl.min_bracelet_id
    FROM public.referrals ref
    JOIN public.commission_levels cl ON cl.level = ref.depth
    WHERE ref.descendant_id = NEW.buyer_id AND ref.depth BETWEEN 1 AND 7
  LOOP
    -- Calificación por rango: beneficiario debe tener pulsera >= min_bracelet_id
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
$$;

REVOKE EXECUTE ON FUNCTION public.distribute_commissions() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS trg_distribute_commissions ON public.purchases;
CREATE TRIGGER trg_distribute_commissions
BEFORE INSERT OR UPDATE OF status ON public.purchases
FOR EACH ROW EXECUTE FUNCTION public.distribute_commissions();
