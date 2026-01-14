-- Speech Therapy Financial Reporting Dashboard Schema
-- This schema stores aggregated report metrics (NO patient/PHI data)

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Report imports table: tracks each upload run
CREATE TABLE IF NOT EXISTS report_imports (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    report_type TEXT NOT NULL CHECK (report_type IN ('avg_charges_collections', 'charges_by_provider', 'billing_efficiency')),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    source_filename TEXT,
    imported_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_report_imports_report_type ON report_imports(report_type);
CREATE INDEX idx_report_imports_dates ON report_imports(start_date, end_date);
CREATE INDEX idx_report_imports_imported_at ON report_imports(imported_at DESC);

-- Lookup tables
CREATE TABLE IF NOT EXISTS clinics (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS insurances (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS providers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Average charges and collections report
CREATE TABLE IF NOT EXISTS rpt_avg_charges_collections (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    import_id UUID NOT NULL REFERENCES report_imports(id) ON DELETE CASCADE,
    clinic_id UUID NOT NULL REFERENCES clinics(id) ON DELETE CASCADE,
    primary_insurance_id UUID NOT NULL REFERENCES insurances(id) ON DELETE CASCADE,
    avg_charge DECIMAL(12, 2) NOT NULL,
    avg_collection DECIMAL(12, 2) NOT NULL,
    visit_count INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(import_id, clinic_id, primary_insurance_id)
);

CREATE INDEX idx_avg_charges_import ON rpt_avg_charges_collections(import_id);
CREATE INDEX idx_avg_charges_clinic ON rpt_avg_charges_collections(clinic_id);
CREATE INDEX idx_avg_charges_insurance ON rpt_avg_charges_collections(primary_insurance_id);

-- Charges by provider report
CREATE TABLE IF NOT EXISTS rpt_charges_by_provider (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    import_id UUID NOT NULL REFERENCES report_imports(id) ON DELETE CASCADE,
    clinic_id UUID NOT NULL REFERENCES clinics(id) ON DELETE CASCADE,
    provider_id UUID NOT NULL REFERENCES providers(id) ON DELETE CASCADE,
    insurance_id UUID NOT NULL REFERENCES insurances(id) ON DELETE CASCADE,
    discipline TEXT, -- 'ST' or 'OT' or NULL
    visit_date DATE, -- Optional: can be NULL for aggregated data
    total_charges DECIMAL(12, 2) NOT NULL,
    visit_count INTEGER NOT NULL DEFAULT 0,
    unit_count INTEGER, -- For OT (unit-based), NULL for ST (per-visit)
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_charges_provider_import ON rpt_charges_by_provider(import_id);
CREATE INDEX idx_charges_provider_clinic ON rpt_charges_by_provider(clinic_id);
CREATE INDEX idx_charges_provider_provider ON rpt_charges_by_provider(provider_id);
CREATE INDEX idx_charges_provider_insurance ON rpt_charges_by_provider(insurance_id);
CREATE INDEX idx_charges_provider_discipline ON rpt_charges_by_provider(discipline);
CREATE INDEX idx_charges_provider_visit_date ON rpt_charges_by_provider(visit_date);

-- Billing efficiency report
CREATE TABLE IF NOT EXISTS rpt_billing_efficiency (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    import_id UUID NOT NULL REFERENCES report_imports(id) ON DELETE CASCADE,
    insurance_id UUID NOT NULL REFERENCES insurances(id) ON DELETE CASCADE,
    total_charges DECIMAL(12, 2) NOT NULL,
    total_collections DECIMAL(12, 2) NOT NULL,
    total_claims INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(import_id, insurance_id)
);

CREATE INDEX idx_billing_efficiency_import ON rpt_billing_efficiency(import_id);
CREATE INDEX idx_billing_efficiency_insurance ON rpt_billing_efficiency(insurance_id);

