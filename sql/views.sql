-- Dashboard-ready SQL Views
-- These views return data in shapes optimized for the React frontend

-- ============================================
-- Average Charges & Collections View
-- ============================================
-- Returns data with totals and primary % collected
CREATE OR REPLACE VIEW v_avg_charges_collections AS
SELECT 
    ri.id as import_id,
    ri.report_type,
    ri.start_date,
    ri.end_date,
    ri.source_filename,
    ri.imported_at,
    c.name as clinic_name,
    ins.name as primary_insurance_name,
    r.avg_charge,
    r.avg_collection,
    r.visit_count,
    CASE 
        WHEN r.avg_charge > 0 THEN (r.avg_collection / r.avg_charge * 100)
        ELSE 0
    END as collection_percentage,
    (r.avg_charge * r.visit_count) as total_charges,
    (r.avg_collection * r.visit_count) as total_collections
FROM rpt_avg_charges_collections r
JOIN report_imports ri ON r.import_id = ri.id
JOIN clinics c ON r.clinic_id = c.id
JOIN insurances ins ON r.primary_insurance_id = ins.id
ORDER BY ri.imported_at DESC, c.name, ins.name;

-- Summary totals view for avg charges (for summary card)
CREATE OR REPLACE VIEW v_avg_charges_summary AS
SELECT 
    ri.id as import_id,
    ri.start_date,
    ri.end_date,
    SUM(r.avg_charge * r.visit_count) as total_charges,
    SUM(r.avg_collection * r.visit_count) as total_collections,
    SUM(r.visit_count) as total_visits,
    CASE 
        WHEN SUM(r.avg_charge * r.visit_count) > 0 
        THEN (SUM(r.avg_collection * r.visit_count) / SUM(r.avg_charge * r.visit_count) * 100)
        ELSE 0
    END as overall_collection_percentage
FROM rpt_avg_charges_collections r
JOIN report_imports ri ON r.import_id = ri.id
GROUP BY ri.id, ri.start_date, ri.end_date;

-- ============================================
-- Charges by Provider View
-- ============================================
-- Handles OT (unit-based) vs ST (per-visit) reporting
CREATE OR REPLACE VIEW v_charges_by_provider AS
SELECT 
    ri.id as import_id,
    ri.report_type,
    ri.start_date,
    ri.end_date,
    ri.source_filename,
    ri.imported_at,
    c.name as clinic_name,
    p.name as provider_name,
    ins.name as insurance_name,
    r.discipline,
    r.visit_date,
    r.total_charges,
    r.visit_count,
    r.unit_count,
    -- Calculate avg charge per visit for ST, avg charge per unit for OT
    CASE 
        WHEN r.discipline = 'OT' AND r.unit_count > 0 THEN (r.total_charges / r.unit_count)
        WHEN r.discipline = 'ST' AND r.visit_count > 0 THEN (r.total_charges / r.visit_count)
        WHEN r.visit_count > 0 THEN (r.total_charges / r.visit_count)
        ELSE r.total_charges
    END as avg_charge_per_unit_or_visit
FROM rpt_charges_by_provider r
JOIN report_imports ri ON r.import_id = ri.id
JOIN clinics c ON r.clinic_id = c.id
JOIN providers p ON r.provider_id = p.id
JOIN insurances ins ON r.insurance_id = ins.id
ORDER BY ri.imported_at DESC, c.name, p.name, ins.name, r.visit_date;

-- ============================================
-- Billing Efficiency View
-- ============================================
CREATE OR REPLACE VIEW v_billing_efficiency AS
SELECT 
    ri.id as import_id,
    ri.report_type,
    ri.start_date,
    ri.end_date,
    ri.source_filename,
    ri.imported_at,
    ins.name as insurance_name,
    r.total_charges,
    r.total_collections,
    r.total_claims,
    CASE 
        WHEN r.total_charges > 0 THEN (r.total_collections / r.total_charges * 100)
        ELSE 0
    END as collection_percentage,
    CASE 
        WHEN r.total_claims > 0 THEN (r.total_charges / r.total_claims)
        ELSE 0
    END as avg_charge_per_claim,
    CASE 
        WHEN r.total_claims > 0 THEN (r.total_collections / r.total_claims)
        ELSE 0
    END as avg_collection_per_claim
FROM rpt_billing_efficiency r
JOIN report_imports ri ON r.import_id = ri.id
JOIN insurances ins ON r.insurance_id = ins.id
ORDER BY ri.imported_at DESC, ins.name;

