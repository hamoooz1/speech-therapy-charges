-- Compatibility Functions and Views for Existing Schema
-- These work with the existing table structure:
-- - clinics (clinic_name)
-- - insurances (insurance_name)  
-- - providers (provider_name)
-- - report_imports (not report_runs)
-- - rpt_avg_charges_collections (with payments, writeoffs, primary_payments, etc.)
-- - rpt_billing_efficiency (with visits_without_payment)

-- ============================================
-- VIEW: Average Charges & Collections
-- ============================================
CREATE OR REPLACE VIEW v_avg_charges_collections AS
SELECT 
    ri.id as import_id,
    ri.report_type,
    ri.start_date,
    ri.end_date,
    ri.source_filename,
    ri.uploaded_at as imported_at,
    c.clinic_name,
    ins.insurance_name as primary_insurance_name,
    r.visits,
    r.charges,
    r.payments,
    r.writeoffs,
    (r.payments + r.writeoffs) as total_collected,
    r.primary_payments,
    r.secondary_payments,
    r.tertiary_payments,
    r.other_payments,
    r.patient_payments,
    r.primary_pct_collected,
    CASE 
        WHEN r.charges > 0 THEN ((r.payments + r.writeoffs) / r.charges * 100)
        ELSE 0
    END as overall_pct_collected
FROM rpt_avg_charges_collections r
JOIN report_imports ri ON r.import_id = ri.id
JOIN clinics c ON r.clinic_id = c.id
JOIN insurances ins ON r.primary_insurance_id = ins.id
ORDER BY ri.uploaded_at DESC, c.clinic_name, ins.insurance_name;

-- ============================================
-- FUNCTION: Get KPI Summary with Filters
-- ============================================
CREATE OR REPLACE FUNCTION get_kpi_summary(
    p_date_from DATE DEFAULT NULL,
    p_date_to DATE DEFAULT NULL,
    p_facility TEXT DEFAULT NULL,
    p_insurance TEXT DEFAULT NULL
)
RETURNS TABLE (
    total_visits BIGINT,
    total_charges NUMERIC,
    total_collected NUMERIC,
    overall_pct_collected NUMERIC,
    total_payments_primary NUMERIC,
    total_payments_secondary NUMERIC,
    total_payments_tertiary NUMERIC,
    total_payments_other NUMERIC,
    total_payments_patient NUMERIC,
    total_writeoffs NUMERIC
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        SUM(r.visits)::BIGINT as total_visits,
        SUM(r.charges) as total_charges,
        SUM(r.payments + r.writeoffs) as total_collected,
        CASE 
            WHEN SUM(r.charges) > 0 THEN 
                (SUM(r.payments + r.writeoffs) / SUM(r.charges) * 100)
            ELSE 0
        END as overall_pct_collected,
        SUM(r.primary_payments) as total_payments_primary,
        SUM(r.secondary_payments) as total_payments_secondary,
        SUM(r.tertiary_payments) as total_payments_tertiary,
        SUM(r.other_payments) as total_payments_other,
        SUM(r.patient_payments) as total_payments_patient,
        SUM(r.writeoffs) as total_writeoffs
    FROM rpt_avg_charges_collections r
    JOIN report_imports ri ON r.import_id = ri.id
    JOIN clinics c ON r.clinic_id = c.id
    WHERE 
        (p_date_from IS NULL OR ri.start_date >= p_date_from)
        AND (p_date_to IS NULL OR ri.end_date <= p_date_to)
        AND (p_facility IS NULL OR c.clinic_name ILIKE '%' || p_facility || '%')
        AND (p_insurance IS NULL OR EXISTS (
            SELECT 1 FROM insurances i 
            WHERE i.id = r.primary_insurance_id 
            AND i.insurance_name ILIKE '%' || p_insurance || '%'
        ));
END;
$$ LANGUAGE plpgsql STABLE;

-- ============================================
-- FUNCTION: Get Summary by Facility
-- ============================================
CREATE OR REPLACE FUNCTION get_summary_by_facility(
    p_date_from DATE DEFAULT NULL,
    p_date_to DATE DEFAULT NULL,
    p_facility TEXT DEFAULT NULL,
    p_insurance TEXT DEFAULT NULL
)
RETURNS TABLE (
    facility_name TEXT,
    total_visits BIGINT,
    total_charges NUMERIC,
    total_collected NUMERIC,
    pct_collected NUMERIC
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        c.clinic_name as facility_name,
        SUM(r.visits)::BIGINT as total_visits,
        SUM(r.charges) as total_charges,
        SUM(r.payments + r.writeoffs) as total_collected,
        CASE 
            WHEN SUM(r.charges) > 0 THEN 
                (SUM(r.payments + r.writeoffs) / SUM(r.charges) * 100)
            ELSE 0
        END as pct_collected
    FROM rpt_avg_charges_collections r
    JOIN report_imports ri ON r.import_id = ri.id
    JOIN clinics c ON r.clinic_id = c.id
    WHERE 
        (p_date_from IS NULL OR ri.start_date >= p_date_from)
        AND (p_date_to IS NULL OR ri.end_date <= p_date_to)
        AND (p_facility IS NULL OR c.clinic_name ILIKE '%' || p_facility || '%')
        AND (p_insurance IS NULL OR EXISTS (
            SELECT 1 FROM insurances i 
            WHERE i.id = r.primary_insurance_id 
            AND i.insurance_name ILIKE '%' || p_insurance || '%'
        ))
    GROUP BY c.clinic_name
    ORDER BY c.clinic_name;
END;
$$ LANGUAGE plpgsql STABLE;

-- ============================================
-- FUNCTION: Get Summary by Insurance
-- ============================================
CREATE OR REPLACE FUNCTION get_summary_by_insurance(
    p_date_from DATE DEFAULT NULL,
    p_date_to DATE DEFAULT NULL,
    p_facility TEXT DEFAULT NULL,
    p_insurance TEXT DEFAULT NULL
)
RETURNS TABLE (
    insurance_name TEXT,
    total_visits BIGINT,
    total_charges NUMERIC,
    total_collected NUMERIC,
    pct_collected NUMERIC
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        ins.insurance_name,
        SUM(r.visits)::BIGINT as total_visits,
        SUM(r.charges) as total_charges,
        SUM(r.payments + r.writeoffs) as total_collected,
        CASE 
            WHEN SUM(r.charges) > 0 THEN 
                (SUM(r.payments + r.writeoffs) / SUM(r.charges) * 100)
            ELSE 0
        END as pct_collected
    FROM rpt_avg_charges_collections r
    JOIN report_imports ri ON r.import_id = ri.id
    JOIN insurances ins ON r.primary_insurance_id = ins.id
    JOIN clinics c ON r.clinic_id = c.id
    WHERE 
        (p_date_from IS NULL OR ri.start_date >= p_date_from)
        AND (p_date_to IS NULL OR ri.end_date <= p_date_to)
        AND (p_facility IS NULL OR c.clinic_name ILIKE '%' || p_facility || '%')
        AND (p_insurance IS NULL OR ins.insurance_name ILIKE '%' || p_insurance || '%')
    GROUP BY ins.insurance_name
    ORDER BY ins.insurance_name;
END;
$$ LANGUAGE plpgsql STABLE;

-- ============================================
-- FUNCTION: Get Billing Efficiency
-- ============================================
CREATE OR REPLACE FUNCTION get_billing_efficiency(
    p_date_from DATE DEFAULT NULL,
    p_date_to DATE DEFAULT NULL,
    p_facility TEXT DEFAULT NULL,
    p_insurance TEXT DEFAULT NULL
)
RETURNS TABLE (
    id UUID,
    import_id UUID,
    insurance_name TEXT,
    date_from DATE,
    date_to DATE,
    visits INTEGER,
    avg_days_visit_to_batch NUMERIC,
    avg_days_batch_to_payment NUMERIC,
    complete_visits_without_payment INTEGER,
    imported_at TIMESTAMPTZ
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        r.id,
        ri.id as import_id,
        ins.insurance_name,
        ri.start_date as date_from,
        ri.end_date as date_to,
        r.visits,
        r.avg_days_visit_to_batch,
        r.avg_days_batch_to_payment,
        r.visits_without_payment as complete_visits_without_payment,
        ri.uploaded_at as imported_at
    FROM rpt_billing_efficiency r
    JOIN report_imports ri ON r.import_id = ri.id
    JOIN insurances ins ON r.insurance_id = ins.id
    WHERE 
        (p_date_from IS NULL OR ri.start_date >= p_date_from)
        AND (p_date_to IS NULL OR ri.end_date <= p_date_to)
        AND (p_facility IS NULL OR TRUE) -- No facility in billing efficiency table
        AND (p_insurance IS NULL OR ins.insurance_name ILIKE '%' || p_insurance || '%')
    ORDER BY ri.uploaded_at DESC, ins.insurance_name;
END;
$$ LANGUAGE plpgsql STABLE;

-- ============================================
-- GRANT PERMISSIONS
-- ============================================
GRANT EXECUTE ON FUNCTION get_kpi_summary(DATE, DATE, TEXT, TEXT) TO anon;
GRANT EXECUTE ON FUNCTION get_summary_by_facility(DATE, DATE, TEXT, TEXT) TO anon;
GRANT EXECUTE ON FUNCTION get_summary_by_insurance(DATE, DATE, TEXT, TEXT) TO anon;
GRANT EXECUTE ON FUNCTION get_billing_efficiency(DATE, DATE, TEXT, TEXT) TO anon;

GRANT SELECT ON v_avg_charges_collections TO anon;

