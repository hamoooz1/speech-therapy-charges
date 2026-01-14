-- RLS Policies for Existing Schema
-- Enable read-only access for anon users

-- Enable RLS on all tables
ALTER TABLE report_imports ENABLE ROW LEVEL SECURITY;
ALTER TABLE clinics ENABLE ROW LEVEL SECURITY;
ALTER TABLE insurances ENABLE ROW LEVEL SECURITY;
ALTER TABLE providers ENABLE ROW LEVEL SECURITY;
ALTER TABLE rpt_avg_charges_collections ENABLE ROW LEVEL SECURITY;
ALTER TABLE rpt_billing_efficiency ENABLE ROW LEVEL SECURITY;
ALTER TABLE rpt_charges_by_provider ENABLE ROW LEVEL SECURITY;

-- ============================================
-- REPORT IMPORTS: Read-only for anon
-- ============================================
DROP POLICY IF EXISTS "anon_read_report_imports" ON report_imports;
CREATE POLICY "anon_read_report_imports"
    ON report_imports FOR SELECT
    TO anon
    USING (true);

-- ============================================
-- CLINICS: Read-only for anon
-- ============================================
DROP POLICY IF EXISTS "anon_read_clinics" ON clinics;
CREATE POLICY "anon_read_clinics"
    ON clinics FOR SELECT
    TO anon
    USING (true);

-- ============================================
-- INSURANCES: Read-only for anon
-- ============================================
DROP POLICY IF EXISTS "anon_read_insurances" ON insurances;
CREATE POLICY "anon_read_insurances"
    ON insurances FOR SELECT
    TO anon
    USING (true);

-- ============================================
-- PROVIDERS: Read-only for anon
-- ============================================
DROP POLICY IF EXISTS "anon_read_providers" ON providers;
CREATE POLICY "anon_read_providers"
    ON providers FOR SELECT
    TO anon
    USING (true);

-- ============================================
-- REPORT TABLES: Read-only for anon
-- ============================================
DROP POLICY IF EXISTS "anon_read_avg_charges_collections" ON rpt_avg_charges_collections;
CREATE POLICY "anon_read_avg_charges_collections"
    ON rpt_avg_charges_collections FOR SELECT
    TO anon
    USING (true);

DROP POLICY IF EXISTS "anon_read_billing_efficiency" ON rpt_billing_efficiency;
CREATE POLICY "anon_read_billing_efficiency"
    ON rpt_billing_efficiency FOR SELECT
    TO anon
    USING (true);

DROP POLICY IF EXISTS "anon_read_charges_by_provider" ON rpt_charges_by_provider;
CREATE POLICY "anon_read_charges_by_provider"
    ON rpt_charges_by_provider FOR SELECT
    TO anon
    USING (true);

