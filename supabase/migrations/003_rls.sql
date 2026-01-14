-- Row Level Security (RLS) Policies
-- Read-only access for anon users (dashboard)
-- No write access (imports done server-side)

-- Enable RLS on all tables
ALTER TABLE report_runs ENABLE ROW LEVEL SECURITY;
ALTER TABLE facilities ENABLE ROW LEVEL SECURITY;
ALTER TABLE insurances ENABLE ROW LEVEL SECURITY;
ALTER TABLE providers ENABLE ROW LEVEL SECURITY;
ALTER TABLE rpt_avg_charges_collections ENABLE ROW LEVEL SECURITY;
ALTER TABLE rpt_billing_efficiency ENABLE ROW LEVEL SECURITY;
ALTER TABLE rpt_charges_by_provider ENABLE ROW LEVEL SECURITY;

-- Enable RLS on views (views inherit from base tables, but we ensure policies exist)
-- Note: Views don't have RLS themselves, but access is controlled via base tables

-- ============================================
-- REPORT RUNS: Read-only for anon
-- ============================================
DROP POLICY IF EXISTS "anon_read_report_runs" ON report_runs;
CREATE POLICY "anon_read_report_runs"
    ON report_runs FOR SELECT
    TO anon
    USING (true);

-- ============================================
-- FACILITIES: Read-only for anon
-- ============================================
DROP POLICY IF EXISTS "anon_read_facilities" ON facilities;
CREATE POLICY "anon_read_facilities"
    ON facilities FOR SELECT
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

-- ============================================
-- GRANT EXECUTE ON FUNCTIONS
-- ============================================
-- Allow anon users to execute dashboard functions
GRANT EXECUTE ON FUNCTION get_kpi_summary(DATE, DATE, TEXT, TEXT) TO anon;
GRANT EXECUTE ON FUNCTION get_summary_by_facility(DATE, DATE, TEXT, TEXT) TO anon;
GRANT EXECUTE ON FUNCTION get_summary_by_insurance(DATE, DATE, TEXT, TEXT) TO anon;
GRANT EXECUTE ON FUNCTION get_billing_efficiency(DATE, DATE, TEXT, TEXT) TO anon;

-- ============================================
-- GRANT SELECT ON VIEWS
-- ============================================
-- Views are accessible if base tables are accessible, but explicit grants are good practice
GRANT SELECT ON v_avg_charges_collections TO anon;
GRANT SELECT ON v_kpi_summary TO anon;
GRANT SELECT ON v_summary_by_facility TO anon;
GRANT SELECT ON v_summary_by_insurance TO anon;
GRANT SELECT ON v_billing_efficiency TO anon;

