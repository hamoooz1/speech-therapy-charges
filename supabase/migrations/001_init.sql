-- Speech Therapy Financial Reporting Warehouse
-- NO PHI/PII stored - only aggregated metrics from EMR PDF reports
-- Supports idempotent imports via SHA256 deduplication

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "citext";

-- ============================================
-- REPORT RUNS TRACKING TABLE
-- ============================================
-- Tracks each import run for deduplication
CREATE TABLE IF NOT EXISTS report_runs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    report_type TEXT NOT NULL CHECK (report_type IN ('avg_charges_collections', 'billing_efficiency', 'charges_by_provider')),
    facility TEXT, -- Facility name from report (can be NULL for connection-level totals)
    date_from DATE NOT NULL,
    date_to DATE NOT NULL,
    source_file_sha256 TEXT NOT NULL, -- SHA256 hash of source PDF/file
    imported_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    -- Prevent duplicate imports of same file
    UNIQUE(report_type, facility, date_from, date_to, source_file_sha256)
);

CREATE INDEX idx_report_runs_type ON report_runs(report_type);
CREATE INDEX idx_report_runs_dates ON report_runs(date_from, date_to);
CREATE INDEX idx_report_runs_facility ON report_runs(facility);
CREATE INDEX idx_report_runs_imported_at ON report_runs(imported_at DESC);

-- ============================================
-- DIMENSION TABLES
-- ============================================
-- Facilities (clinics)
CREATE TABLE IF NOT EXISTS facilities (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name CITEXT NOT NULL UNIQUE, -- Case-insensitive matching
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_facilities_name ON facilities(name);

-- Insurances (payers)
CREATE TABLE IF NOT EXISTS insurances (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name CITEXT NOT NULL UNIQUE, -- Case-insensitive matching
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_insurances_name ON insurances(name);

-- Providers (rendering providers)
CREATE TABLE IF NOT EXISTS providers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name CITEXT NOT NULL UNIQUE, -- Case-insensitive matching
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_providers_name ON providers(name);

-- ============================================
-- REPORT 1: Average Charges and Collections by Primary Insurance
-- ============================================
CREATE TABLE IF NOT EXISTS rpt_avg_charges_collections (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    report_run_id UUID NOT NULL REFERENCES report_runs(id) ON DELETE CASCADE,
    facility_id UUID REFERENCES facilities(id) ON DELETE SET NULL, -- NULL for connection totals
    insurance_id UUID NOT NULL REFERENCES insurances(id) ON DELETE CASCADE,
    date_from DATE NOT NULL,
    date_to DATE NOT NULL,
    visits INTEGER NOT NULL DEFAULT 0,
    charges NUMERIC(12,2) NOT NULL DEFAULT 0,
    -- Payment buckets
    payments_primary NUMERIC(12,2) NOT NULL DEFAULT 0,
    payments_secondary NUMERIC(12,2) NOT NULL DEFAULT 0,
    payments_tertiary NUMERIC(12,2) NOT NULL DEFAULT 0,
    payments_other NUMERIC(12,2) NOT NULL DEFAULT 0,
    payments_patient NUMERIC(12,2) NOT NULL DEFAULT 0,
    -- Writeoff buckets
    writeoffs_primary NUMERIC(12,2) NOT NULL DEFAULT 0,
    writeoffs_secondary NUMERIC(12,2) NOT NULL DEFAULT 0,
    writeoffs_tertiary NUMERIC(12,2) NOT NULL DEFAULT 0,
    writeoffs_other NUMERIC(12,2) NOT NULL DEFAULT 0,
    writeoffs_patient NUMERIC(12,2) NOT NULL DEFAULT 0,
    -- Calculated: total payments = sum of all payment buckets
    -- Calculated: total writeoffs = sum of all writeoff buckets
    -- Calculated: primary_pct_collected = (payments_primary + writeoffs_primary) / charges * 100
    primary_pct_collected NUMERIC(6,2), -- Percentage collected from primary payer
    -- Deduplication fields
    row_hash TEXT NOT NULL, -- SHA256 of normalized row fields for change detection
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    -- Unique constraint for idempotent upserts
    -- Key: report_run + facility + insurance + date range
    UNIQUE(report_run_id, facility_id, insurance_id, date_from, date_to)
);

CREATE INDEX idx_avg_charges_run ON rpt_avg_charges_collections(report_run_id);
CREATE INDEX idx_avg_charges_facility ON rpt_avg_charges_collections(facility_id);
CREATE INDEX idx_avg_charges_insurance ON rpt_avg_charges_collections(insurance_id);
CREATE INDEX idx_avg_charges_dates ON rpt_avg_charges_collections(date_from, date_to);
CREATE INDEX idx_avg_charges_row_hash ON rpt_avg_charges_collections(row_hash);

-- ============================================
-- REPORT 2: Billing Efficiency
-- ============================================
CREATE TABLE IF NOT EXISTS rpt_billing_efficiency (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    report_run_id UUID NOT NULL REFERENCES report_runs(id) ON DELETE CASCADE,
    insurance_group TEXT, -- Insurance group/name (can be flexible)
    insurance_id UUID REFERENCES insurances(id) ON DELETE SET NULL, -- Normalized if possible
    date_from DATE NOT NULL,
    date_to DATE NOT NULL,
    visits INTEGER NOT NULL DEFAULT 0,
    avg_days_visit_to_batch NUMERIC(6,2), -- Average days from visit to batch
    avg_days_batch_to_payment NUMERIC(6,2), -- Average days from batch to payment
    complete_visits_without_payment INTEGER NOT NULL DEFAULT 0, -- Visits completed but not paid
    -- Deduplication fields
    row_hash TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    -- Unique constraint for idempotent upserts
    -- Key: report_run + insurance_group + date range
    UNIQUE(report_run_id, insurance_group, date_from, date_to)
);

CREATE INDEX idx_billing_efficiency_run ON rpt_billing_efficiency(report_run_id);
CREATE INDEX idx_billing_efficiency_insurance ON rpt_billing_efficiency(insurance_id);
CREATE INDEX idx_billing_efficiency_group ON rpt_billing_efficiency(insurance_group);
CREATE INDEX idx_billing_efficiency_dates ON rpt_billing_efficiency(date_from, date_to);
CREATE INDEX idx_billing_efficiency_row_hash ON rpt_billing_efficiency(row_hash);

-- ============================================
-- REPORT 3: Charges by Rendering Provider
-- ============================================
-- Flexible schema for provider-level aggregates
-- Columns determined from PDF during import, but we provide a stable base schema
CREATE TABLE IF NOT EXISTS rpt_charges_by_provider (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    report_run_id UUID NOT NULL REFERENCES report_runs(id) ON DELETE CASCADE,
    facility_id UUID REFERENCES facilities(id) ON DELETE SET NULL,
    provider_id UUID REFERENCES providers(id) ON DELETE SET NULL,
    provider_name TEXT, -- Raw name if not normalized
    date_from DATE NOT NULL,
    date_to DATE NOT NULL,
    -- Flexible JSONB column for additional metrics from PDF
    -- Examples: service_line, units, charges_by_service, etc.
    metrics JSONB,
    -- Common fields we expect
    total_charges NUMERIC(12,2) NOT NULL DEFAULT 0,
    total_visits INTEGER,
    total_units INTEGER, -- For OT (unit-based)
    discipline TEXT, -- 'ST' or 'OT' if available
    -- Deduplication fields
    row_hash TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    -- Unique constraint for idempotent upserts
    -- Key: report_run + facility + provider + date range
    UNIQUE(report_run_id, facility_id, provider_id, date_from, date_to, provider_name)
);

CREATE INDEX idx_charges_provider_run ON rpt_charges_by_provider(report_run_id);
CREATE INDEX idx_charges_provider_facility ON rpt_charges_by_provider(facility_id);
CREATE INDEX idx_charges_provider_provider ON rpt_charges_by_provider(provider_id);
CREATE INDEX idx_charges_provider_dates ON rpt_charges_by_provider(date_from, date_to);
CREATE INDEX idx_charges_provider_row_hash ON rpt_charges_by_provider(row_hash);
CREATE INDEX idx_charges_provider_metrics ON rpt_charges_by_provider USING GIN(metrics);

-- ============================================
-- HELPER FUNCTION: Calculate row hash
-- ============================================
-- Function to generate deterministic hash for deduplication
CREATE OR REPLACE FUNCTION calculate_row_hash(
    p_fields TEXT[]
) RETURNS TEXT AS $$
BEGIN
    -- Sort fields and concatenate for deterministic hash
    RETURN encode(digest(array_to_string(p_fields, '|'), 'sha256'), 'hex');
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- ============================================
-- HELPER FUNCTION: Upsert facility
-- ============================================
CREATE OR REPLACE FUNCTION upsert_facility(p_name TEXT)
RETURNS UUID AS $$
DECLARE
    v_id UUID;
BEGIN
    INSERT INTO facilities (name)
    VALUES (p_name)
    ON CONFLICT (name) DO UPDATE SET name = EXCLUDED.name
    RETURNING id INTO v_id;
    RETURN v_id;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- HELPER FUNCTION: Upsert insurance
-- ============================================
CREATE OR REPLACE FUNCTION upsert_insurance(p_name TEXT)
RETURNS UUID AS $$
DECLARE
    v_id UUID;
BEGIN
    INSERT INTO insurances (name)
    VALUES (p_name)
    ON CONFLICT (name) DO UPDATE SET name = EXCLUDED.name
    RETURNING id INTO v_id;
    RETURN v_id;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- HELPER FUNCTION: Upsert provider
-- ============================================
CREATE OR REPLACE FUNCTION upsert_provider(p_name TEXT)
RETURNS UUID AS $$
DECLARE
    v_id UUID;
BEGIN
    INSERT INTO providers (name)
    VALUES (p_name)
    ON CONFLICT (name) DO UPDATE SET name = EXCLUDED.name
    RETURNING id INTO v_id;
    RETURN v_id;
END;
$$ LANGUAGE plpgsql;

