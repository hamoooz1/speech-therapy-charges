-- Row Level Security (RLS) Policies
-- Two modes available: A) Public read-only, B) Auth-required (default)

-- Enable RLS on all tables
ALTER TABLE report_imports ENABLE ROW LEVEL SECURITY;
ALTER TABLE clinics ENABLE ROW LEVEL SECURITY;
ALTER TABLE insurances ENABLE ROW LEVEL SECURITY;
ALTER TABLE providers ENABLE ROW LEVEL SECURITY;
ALTER TABLE rpt_avg_charges_collections ENABLE ROW LEVEL SECURITY;
ALTER TABLE rpt_charges_by_provider ENABLE ROW LEVEL SECURITY;
ALTER TABLE rpt_billing_efficiency ENABLE ROW LEVEL SECURITY;

-- ============================================
-- MODE B: Auth-required read-only (DEFAULT)
-- ============================================
-- Only authenticated users can SELECT from tables
-- To switch to public mode, drop these policies and use the ones in MODE A section below

-- Report imports
DROP POLICY IF EXISTS "Authenticated users can view report imports" ON report_imports;
CREATE POLICY "Authenticated users can view report imports"
    ON report_imports FOR SELECT
    TO authenticated
    USING (true);

-- Clinics
DROP POLICY IF EXISTS "Authenticated users can view clinics" ON clinics;
CREATE POLICY "Authenticated users can view clinics"
    ON clinics FOR SELECT
    TO authenticated
    USING (true);

-- Insurances
DROP POLICY IF EXISTS "Authenticated users can view insurances" ON insurances;
CREATE POLICY "Authenticated users can view insurances"
    ON insurances FOR SELECT
    TO authenticated
    USING (true);

-- Providers
DROP POLICY IF EXISTS "Authenticated users can view providers" ON providers;
CREATE POLICY "Authenticated users can view providers"
    ON providers FOR SELECT
    TO authenticated
    USING (true);

-- Average charges collections
DROP POLICY IF EXISTS "Authenticated users can view avg charges collections" ON rpt_avg_charges_collections;
CREATE POLICY "Authenticated users can view avg charges collections"
    ON rpt_avg_charges_collections FOR SELECT
    TO authenticated
    USING (true);

-- Charges by provider
DROP POLICY IF EXISTS "Authenticated users can view charges by provider" ON rpt_charges_by_provider;
CREATE POLICY "Authenticated users can view charges by provider"
    ON rpt_charges_by_provider FOR SELECT
    TO authenticated
    USING (true);

-- Billing efficiency
DROP POLICY IF EXISTS "Authenticated users can view billing efficiency" ON rpt_billing_efficiency;
CREATE POLICY "Authenticated users can view billing efficiency"
    ON rpt_billing_efficiency FOR SELECT
    TO authenticated
    USING (true);

-- ============================================
-- MODE A: Public read-only (COMMENTED OUT)
-- ============================================
-- To switch to public mode:
-- 1. Drop all policies above (or comment them out)
-- 2. Uncomment the policies below
-- 3. Run this file again

/*
-- Report imports
DROP POLICY IF EXISTS "Public can view report imports" ON report_imports;
CREATE POLICY "Public can view report imports"
    ON report_imports FOR SELECT
    TO anon
    USING (true);

-- Clinics
DROP POLICY IF EXISTS "Public can view clinics" ON clinics;
CREATE POLICY "Public can view clinics"
    ON clinics FOR SELECT
    TO anon
    USING (true);

-- Insurances
DROP POLICY IF EXISTS "Public can view insurances" ON insurances;
CREATE POLICY "Public can view insurances"
    ON insurances FOR SELECT
    TO anon
    USING (true);

-- Providers
DROP POLICY IF EXISTS "Public can view providers" ON providers;
CREATE POLICY "Public can view providers"
    ON providers FOR SELECT
    TO anon
    USING (true);

-- Average charges collections
DROP POLICY IF EXISTS "Public can view avg charges collections" ON rpt_avg_charges_collections;
CREATE POLICY "Public can view avg charges collections"
    ON rpt_avg_charges_collections FOR SELECT
    TO anon
    USING (true);

-- Charges by provider
DROP POLICY IF EXISTS "Public can view charges by provider" ON rpt_charges_by_provider;
CREATE POLICY "Public can view charges by provider"
    ON rpt_charges_by_provider FOR SELECT
    TO anon
    USING (true);

-- Billing efficiency
DROP POLICY IF EXISTS "Public can view billing efficiency" ON rpt_billing_efficiency;
CREATE POLICY "Public can view billing efficiency"
    ON rpt_billing_efficiency FOR SELECT
    TO anon
    USING (true);
*/

