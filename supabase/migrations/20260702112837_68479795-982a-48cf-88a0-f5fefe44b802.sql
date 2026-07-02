
-- =========================================
-- FASE 2: Fundación MLM Ventapps
-- =========================================

-- 1. ENUM DE ROLES
CREATE TYPE public.app_role AS ENUM ('admin', 'vendedor', 'comprador', 'proveedor');

-- 2. ENUM DE ESTADOS
CREATE TYPE public.kyc_status AS ENUM ('pendiente', 'aprobado', 'rechazado');
CREATE TYPE public.purchase_status AS ENUM ('pendiente', 'pagado', 'cancelado', 'reembolsado');
CREATE TYPE public.commission_status AS ENUM ('pendiente', 'pagada', 'cancelada');
CREATE TYPE public.payment_method AS ENUM ('stripe', 'banca_local', 'saldo');

-- =========================================
-- 3. CATÁLOGO DE PULSERAS OCEÁNICAS (público)
-- =========================================
CREATE TABLE public.bracelets (
  id INT PRIMARY KEY,
  name TEXT NOT NULL,
  price_usd NUMERIC(10,2) NOT NULL,
  commission_pct NUMERIC(5,2) NOT NULL,
  description TEXT,
  color_hex TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
GRANT SELECT ON public.bracelets TO anon, authenticated;
GRANT ALL ON public.bracelets TO service_role;
ALTER TABLE public.bracelets ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Pulseras visibles para todos" ON public.bracelets FOR SELECT USING (true);

INSERT INTO public.bracelets (id, name, price_usd, commission_pct, description, color_hex) VALUES
  (1, 'Arena',   25.00,  10.00, 'Nivel de entrada - Comienza tu viaje',            '#F5DEB3'),
  (2, 'Playa',   75.00,  12.00, 'Construye tu red inicial',                        '#87CEEB'),
  (3, 'Mar',    200.00,  15.00, 'Expande tu equipo',                               '#1E90FF'),
  (4, 'Estrella',500.00, 18.00, 'Liderazgo en tu comunidad',                       '#FFD700'),
  (5, 'Sol',   1200.00,  20.00, 'Rango élite - Ingresos residuales fuertes',       '#FFA500'),
  (6, 'Perla', 3000.00,  25.00, 'Máximo nivel - Élite Ventapps',                   '#F0EAD6');

-- =========================================
-- 4. PROFILES
-- =========================================
CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT,
  username TEXT UNIQUE,
  phone TEXT,
  country TEXT,
  avatar_url TEXT,
  sponsor_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  current_bracelet_id INT REFERENCES public.bracelets(id) DEFAULT 1,
  referral_code TEXT UNIQUE NOT NULL DEFAULT substr(md5(random()::text), 1, 8),
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE ON public.profiles TO authenticated;
GRANT ALL ON public.profiles TO service_role;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Perfiles visibles autenticados" ON public.profiles FOR SELECT TO authenticated USING (true);
CREATE POLICY "Actualizar propio perfil" ON public.profiles FOR UPDATE TO authenticated USING (auth.uid() = id) WITH CHECK (auth.uid() = id);
CREATE POLICY "Insertar propio perfil" ON public.profiles FOR INSERT TO authenticated WITH CHECK (auth.uid() = id);

-- =========================================
-- 5. USER ROLES (separado - seguridad)
-- =========================================
CREATE TABLE public.user_roles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  role public.app_role NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(user_id, role)
);
GRANT SELECT ON public.user_roles TO authenticated;
GRANT ALL ON public.user_roles TO service_role;
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Ver propios roles" ON public.user_roles FOR SELECT TO authenticated USING (auth.uid() = user_id);

CREATE OR REPLACE FUNCTION public.has_role(_user_id UUID, _role public.app_role)
RETURNS BOOLEAN LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = _user_id AND role = _role);
$$;

CREATE POLICY "Admin ve todos los roles" ON public.user_roles FOR SELECT TO authenticated USING (public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Admin gestiona roles" ON public.user_roles FOR ALL TO authenticated USING (public.has_role(auth.uid(), 'admin')) WITH CHECK (public.has_role(auth.uid(), 'admin'));

-- =========================================
-- 6. KYC
-- =========================================
CREATE TABLE public.kyc_submissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  document_type TEXT NOT NULL,
  document_number TEXT NOT NULL,
  document_url TEXT,
  selfie_url TEXT,
  status public.kyc_status NOT NULL DEFAULT 'pendiente',
  reviewed_by UUID REFERENCES auth.users(id),
  reviewed_at TIMESTAMPTZ,
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE ON public.kyc_submissions TO authenticated;
GRANT ALL ON public.kyc_submissions TO service_role;
ALTER TABLE public.kyc_submissions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Ver propio KYC" ON public.kyc_submissions FOR SELECT TO authenticated USING (auth.uid() = user_id OR public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Enviar propio KYC" ON public.kyc_submissions FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Admin revisa KYC" ON public.kyc_submissions FOR UPDATE TO authenticated USING (public.has_role(auth.uid(), 'admin'));

-- =========================================
-- 7. REFERRALS (árbol genealógico hasta 7 niveles)
-- =========================================
CREATE TABLE public.referrals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ancestor_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  descendant_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  depth SMALLINT NOT NULL CHECK (depth BETWEEN 1 AND 7),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(ancestor_id, descendant_id)
);
CREATE INDEX idx_referrals_ancestor ON public.referrals(ancestor_id, depth);
CREATE INDEX idx_referrals_descendant ON public.referrals(descendant_id);
GRANT SELECT ON public.referrals TO authenticated;
GRANT ALL ON public.referrals TO service_role;
ALTER TABLE public.referrals ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Ver mi red" ON public.referrals FOR SELECT TO authenticated USING (auth.uid() = ancestor_id OR auth.uid() = descendant_id OR public.has_role(auth.uid(), 'admin'));

-- =========================================
-- 8. PURCHASES
-- =========================================
CREATE TABLE public.purchases (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  buyer_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  bracelet_id INT NOT NULL REFERENCES public.bracelets(id),
  amount_usd NUMERIC(10,2) NOT NULL,
  payment_method public.payment_method NOT NULL,
  payment_reference TEXT,
  status public.purchase_status NOT NULL DEFAULT 'pendiente',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  paid_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_purchases_buyer ON public.purchases(buyer_id);
GRANT SELECT, INSERT, UPDATE ON public.purchases TO authenticated;
GRANT ALL ON public.purchases TO service_role;
ALTER TABLE public.purchases ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Ver propias compras" ON public.purchases FOR SELECT TO authenticated USING (auth.uid() = buyer_id OR public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Crear propias compras" ON public.purchases FOR INSERT TO authenticated WITH CHECK (auth.uid() = buyer_id);

-- =========================================
-- 9. COMMISSIONS
-- =========================================
CREATE TABLE public.commissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  purchase_id UUID NOT NULL REFERENCES public.purchases(id) ON DELETE CASCADE,
  beneficiary_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  level SMALLINT NOT NULL CHECK (level BETWEEN 1 AND 7),
  percentage NUMERIC(5,2) NOT NULL,
  amount_usd NUMERIC(10,2) NOT NULL,
  status public.commission_status NOT NULL DEFAULT 'pendiente',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  paid_at TIMESTAMPTZ
);
CREATE INDEX idx_commissions_beneficiary ON public.commissions(beneficiary_id, status);
GRANT SELECT ON public.commissions TO authenticated;
GRANT ALL ON public.commissions TO service_role;
ALTER TABLE public.commissions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Ver propias comisiones" ON public.commissions FOR SELECT TO authenticated USING (auth.uid() = beneficiary_id OR public.has_role(auth.uid(), 'admin'));

-- =========================================
-- 10. TRIGGERS
-- =========================================
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER LANGUAGE plpgsql SET search_path = public AS $$
BEGIN NEW.updated_at = now(); RETURN NEW; END;
$$;

CREATE TRIGGER trg_profiles_updated BEFORE UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
CREATE TRIGGER trg_kyc_updated BEFORE UPDATE ON public.kyc_submissions FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
CREATE TRIGGER trg_purchases_updated BEFORE UPDATE ON public.purchases FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- Auto-crear profile + rol comprador al registrarse
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_sponsor_code TEXT;
  v_sponsor_id UUID;
BEGIN
  v_sponsor_code := NEW.raw_user_meta_data->>'sponsor_code';
  IF v_sponsor_code IS NOT NULL THEN
    SELECT id INTO v_sponsor_id FROM public.profiles WHERE referral_code = v_sponsor_code LIMIT 1;
  END IF;

  INSERT INTO public.profiles (id, full_name, username, sponsor_id)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'full_name', split_part(NEW.email, '@', 1)),
    COALESCE(NEW.raw_user_meta_data->>'username', split_part(NEW.email, '@', 1) || '_' || substr(NEW.id::text, 1, 6)),
    v_sponsor_id
  );

  INSERT INTO public.user_roles (user_id, role) VALUES (NEW.id, 'comprador');

  -- Construir árbol genealógico (hasta 7 niveles)
  IF v_sponsor_id IS NOT NULL THEN
    INSERT INTO public.referrals (ancestor_id, descendant_id, depth)
    VALUES (v_sponsor_id, NEW.id, 1);

    INSERT INTO public.referrals (ancestor_id, descendant_id, depth)
    SELECT r.ancestor_id, NEW.id, r.depth + 1
    FROM public.referrals r
    WHERE r.descendant_id = v_sponsor_id AND r.depth < 7;
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
