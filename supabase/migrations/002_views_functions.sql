-- Dashboard Views and Functions
-- Optimized queries for React frontend

-- ============================================
-- VIEW: Average Charges & Collections Summary
-- ============================================
CREATE OR REPLACE VIEW v_avg_charges_collections AS
SELECT 
    r.id,
    rr.id as report_run_id,
    rr.report_type,
    rr.facility as report_facility,
    rr.date_from as report_date_from,
    rr.date_to as report_date_to,
    rr.imported_at,
    COALESCE(f.name, 'Connection Total') as facility_name,
    i.name as insurance_name,
    r.date_from,
    r.date_to,
    r.visits,
    r.charges,
    -- Total payments = sum of all payment buckets
    (r.payments_primary + r.payments_secondary + r.payments_tertiary + r.payments_other + r.payments_patient) as total_payments,
    -- Total writeoffs = sum of all writeoff buckets
    (r.writeoffs_primary + r.writeoffs_secondary + r.writeoffs_tertiary + r.writeoffs_other + r.writeoffs_patient) as total_writeoffs,
    -- Total collected = payments + writeoffs
    (r.payments_primary + r.payments_secondary + r.payments_tertiary + r.payments_other + r.payments_patient +
     r.writeoffs_primary + r.writeoffs_secondary + r.writeoffs_tertiary + r.writeoffs_other + r.writeoffs_patient) as total_collected,
    -- Payment buckets
    r.payments_primary,
    r.payments_secondary,
    r.payments_tertiary,
    r.payments_other,
    r.payments_patient,
    -- Writeoff buckets
    r.writeoffs_primary,
    r.writeoffs_secondary,
    r.writeoffs_tertiary,
    r.writeoffs_other,
    r.writeoffs_patient,
    -- Percentages
    r.primary_pct_collected,
    CASE 
        WHEN r.charges > 0 THEN 
            ((r.payments_primary + r.payments_secondary + r.payments_tertiary + r.payments_other + r.payments_patient +
              r.writeoffs_primary + r.writeoffs_secondary + r.writeoffs_tertiary + r.writeoffs_other + r.writeoffs_patient) / r.charges * 100)
        ELSE 0
    END as overall_pct_collected
FROM rpt_avg_charges_collections r
JOIN report_runs rr ON r.report_run_id = rr.id
LEFT JOIN facilities f ON r.facility_id = f.id
JOIN insurances i ON r.insurance_id = i.id;

-- ============================================
-- VIEW: KPIs Summary (Grand Totals)
-- ============================================
CREATE OR REPLACE VIEW v_kpi_summary AS
SELECT 
    SUM(r.visits) as total_visits,
    SUM(r.charges) as total_charges,
    SUM(r.payments_primary + r.payments_secondary + r.payments_tertiary + r.payments_other + r.payments_patient +
        r.writeoffs_primary + r.writeoffs_secondary + r.writeoffs_tertiary + r.writeoffs_other + r.writeoffs_patient) as total_collected,
    CASE 
        WHEN SUM(r.charges) > 0 THEN 
            (SUM(r.payments_primary + r.payments_secondary + r.payments_tertiary + r.payments_other + r.payments_patient +
                 r.writeoffs_primary + r.writeoffs_secondary + r.writeoffs_tertiary + r.writeoffs_other + r.writeoffs_patient) / SUM(r.charges) * 100)
        ELSE 0
    END as overall_pct_collected,
    -- Payment buckets totals
    SUM(r.payments_primary) as total_payments_primary,
    SUM(r.payments_secondary) as total_payments_secondary,
    SUM(r.payments_tertiary) as total_payments_tertiary,
    SUM(r.payments_other) as total_payments_other,
    SUM(r.payments_patient) as total_payments_patient,
    -- Writeoff buckets totals
    SUM(r.writeoffs_primary) as total_writeoffs_primary,
    SUM(r.writeoffs_secondary) as total_writeoffs_secondary,
    SUM(r.writeoffs_tertiary) as total_writeoffs_tertiary,
    SUM(r.writeoffs_other) as total_writeoffs_other,
    SUM(r.writeoffs_patient) as total_writeoffs_patient
FROM rpt_avg_charges_collections r
JOIN report_runs rr ON r.report_run_id = rr.id;

-- ============================================
-- VIEW: Summary by Facility
-- ============================================
CREATE OR REPLACE VIEW v_summary_by_facility AS
SELECT 
    COALESCE(f.name, 'Connection Total') as facility_name,
    SUM(r.visits) as total_visits,
    SUM(r.charges) as total_charges,
    SUM(r.payments_primary + r.payments_secondary + r.payments_tertiary + r.payments_other + r.payments_patient +
        r.writeoffs_primary + r.writeoffs_secondary + r.writeoffs_tertiary + r.writeoffs_other + r.writeoffs_patient) as total_collected,
    CASE 
        WHEN SUM(r.charges) > 0 THEN 
            (SUM(r.payments_primary + r.payments_secondary + r.payments_tertiary + r.payments_other + r.payments_patient +
                 r.writeoffs_primary + r.writeoffs_secondary + r.writeoffs_tertiary + r.writeoffs_other + r.writeoffs_patient) / SUM(r.charges) * 100)
        ELSE 0
    END as pct_collected
FROM rpt_avg_charges_collections r
JOIN report_runs rr ON r.report_run_id = rr.id
LEFT JOIN facilities f ON r.facility_id = f.id
GROUP BY COALESCE(f.name, 'Connection Total')
ORDER BY facility_name;

-- ============================================
-- VIEW: Summary by Insurance
-- ============================================
CREATE OR REPLACE VIEW v_summary_by_insurance AS
SELECT 
    i.name as insurance_name,
    SUM(r.visits) as total_visits,
    SUM(r.charges) as total_charges,
    SUM(r.payments_primary + r.payments_secondary + r.payments_tertiary + r.payments_other + r.payments_patient +
        r.writeoffs_primary + r.writeoffs_secondary + r.writeoffs_tertiary + r.writeoffs_other + r.writeoffs_patient) as total_collected,
    CASE 
        WHEN SUM(r.charges) > 0 THEN 
            (SUM(r.payments_primary + r.payments_secondary + r.payments_tertiary + r.payments_other + r.payments_patient +
                 r.writeoffs_primary + r.writeoffs_secondary + r.writeoffs_tertiary + r.writeoffs_other + r.writeoffs_patient) / SUM(r.charges) * 100)
        ELSE 0
    END as pct_collected
FROM rpt_avg_charges_collections r
JOIN report_runs rr ON r.report_run_id = rr.id
JOIN insurances i ON r.insurance_id = i.id
GROUP BY i.name
ORDER BY insurance_name;

-- ============================================
-- VIEW: Billing Efficiency
-- ============================================
CREATE OR REPLACE VIEW v_billing_efficiency AS
SELECT 
    r.id,
    rr.id as report_run_id,
    rr.report_type,
    rr.facility as report_facility,
    rr.date_from as report_date_from,
    rr.date_to as report_date_to,
    rr.imported_at,
    COALESCE(i.name, r.insurance_group) as insurance_name,
    r.insurance_group,
    r.date_from,
    r.date_to,
    r.visits,
    r.avg_days_visit_to_batch,
    r.avg_days_batch_to_payment,
    r.complete_visits_without_payment
FROM rpt_billing_efficiency r
JOIN report_runs rr ON r.report_run_id = rr.id
LEFT JOIN insurances i ON r.insurance_id = i.id;

-- ============================================
-- FUNCTION: Get KPIs with filters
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
    total_writeoffs_primary NUMERIC,
    total_writeoffs_secondary NUMERIC,
    total_writeoffs_tertiary NUMERIC,
    total_writeoffs_other NUMERIC,
    total_writeoffs_patient NUMERIC
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        SUM(r.visits)::BIGINT as total_visits,
        SUM(r.charges) as total_charges,
        SUM(r.payments_primary + r.payments_secondary + r.payments_tertiary + r.payments_other + r.payments_patient +
            r.writeoffs_primary + r.writeoffs_secondary + r.writeoffs_tertiary + r.writeoffs_other + r.writeoffs_patient) as total_collected,
        CASE 
            WHEN SUM(r.charges) > 0 THEN 
                (SUM(r.payments_primary + r.payments_secondary + r.payments_tertiary + r.payments_other + r.payments_patient +
                     r.writeoffs_primary + r.writeoffs_secondary + r.writeoffs_tertiary + r.writeoffs_other + r.writeoffs_patient) / SUM(r.charges) * 100)
            ELSE 0
        END as overall_pct_collected,
        SUM(r.payments_primary) as total_payments_primary,
        SUM(r.payments_secondary) as total_payments_secondary,
        SUM(r.payments_tertiary) as total_payments_tertiary,
        SUM(r.payments_other) as total_payments_other,
        SUM(r.payments_patient) as total_payments_patient,
        SUM(r.writeoffs_primary) as total_writeoffs_primary,
        SUM(r.writeoffs_secondary) as total_writeoffs_secondary,
        SUM(r.writeoffs_tertiary) as total_writeoffs_tertiary,
        SUM(r.writeoffs_other) as total_writeoffs_other,
        SUM(r.writeoffs_patient) as total_writeoffs_patient
    FROM rpt_avg_charges_collections r
    JOIN report_runs rr ON r.report_run_id = rr.id
    LEFT JOIN facilities f ON r.facility_id = f.id
    WHERE 
        (p_date_from IS NULL OR r.date_from >= p_date_from)
        AND (p_date_to IS NULL OR r.date_to <= p_date_to)
        AND (p_facility IS NULL OR f.name ILIKE '%' || p_facility || '%' OR r.facility_id IS NULL)
        AND (p_insurance IS NULL OR EXISTS (
            SELECT 1 FROM insurances i 
            WHERE i.id = r.insurance_id 
            AND i.name ILIKE '%' || p_insurance || '%'
        ));
END;
$$ LANGUAGE plpgsql STABLE;

-- ============================================
-- FUNCTION: Get summary by facility with filters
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
        COALESCE(f.name, 'Connection Total') as facility_name,
        SUM(r.visits)::BIGINT as total_visits,
        SUM(r.charges) as total_charges,
        SUM(r.payments_primary + r.payments_secondary + r.payments_tertiary + r.payments_other + r.payments_patient +
            r.writeoffs_primary + r.writeoffs_secondary + r.writeoffs_tertiary + r.writeoffs_other + r.writeoffs_patient) as total_collected,
        CASE 
            WHEN SUM(r.charges) > 0 THEN 
                (SUM(r.payments_primary + r.payments_secondary + r.payments_tertiary + r.payments_other + r.payments_patient +
                     r.writeoffs_primary + r.writeoffs_secondary + r.writeoffs_tertiary + r.writeoffs_other + r.writeoffs_patient) / SUM(r.charges) * 100)
            ELSE 0
        END as pct_collected
    FROM rpt_avg_charges_collections r
    JOIN report_runs rr ON r.report_run_id = rr.id
    LEFT JOIN facilities f ON r.facility_id = f.id
    WHERE 
        (p_date_from IS NULL OR r.date_from >= p_date_from)
        AND (p_date_to IS NULL OR r.date_to <= p_date_to)
        AND (p_facility IS NULL OR f.name ILIKE '%' || p_facility || '%' OR r.facility_id IS NULL)
        AND (p_insurance IS NULL OR EXISTS (
            SELECT 1 FROM insurances i 
            WHERE i.id = r.insurance_id 
            AND i.name ILIKE '%' || p_insurance || '%'
        ))
    GROUP BY COALESCE(f.name, 'Connection Total')
    ORDER BY facility_name;
END;
$$ LANGUAGE plpgsql STABLE;

-- ============================================
-- FUNCTION: Get summary by insurance with filters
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
        i.name as insurance_name,
        SUM(r.visits)::BIGINT as total_visits,
        SUM(r.charges) as total_charges,
        SUM(r.payments_primary + r.payments_secondary + r.payments_tertiary + r.payments_other + r.payments_patient +
            r.writeoffs_primary + r.writeoffs_secondary + r.writeoffs_tertiary + r.writeoffs_other + r.writeoffs_patient) as total_collected,
        CASE 
            WHEN SUM(r.charges) > 0 THEN 
                (SUM(r.payments_primary + r.payments_secondary + r.payments_tertiary + r.payments_other + r.payments_patient +
                     r.writeoffs_primary + r.writeoffs_secondary + r.writeoffs_tertiary + r.writeoffs_other + r.writeoffs_patient) / SUM(r.charges) * 100)
            ELSE 0
        END as pct_collected
    FROM rpt_avg_charges_collections r
    JOIN report_runs rr ON r.report_run_id = rr.id
    JOIN insurances i ON r.insurance_id = i.id
    LEFT JOIN facilities f ON r.facility_id = f.id
    WHERE 
        (p_date_from IS NULL OR r.date_from >= p_date_from)
        AND (p_date_to IS NULL OR r.date_to <= p_date_to)
        AND (p_facility IS NULL OR f.name ILIKE '%' || p_facility || '%' OR r.facility_id IS NULL)
        AND (p_insurance IS NULL OR i.name ILIKE '%' || p_insurance || '%')
    GROUP BY i.name
    ORDER BY insurance_name;
END;
$$ LANGUAGE plpgsql STABLE;

-- ============================================
-- FUNCTION: Get billing efficiency with filters
-- ============================================
CREATE OR REPLACE FUNCTION get_billing_efficiency(
    p_date_from DATE DEFAULT NULL,
    p_date_to DATE DEFAULT NULL,
    p_facility TEXT DEFAULT NULL,
    p_insurance TEXT DEFAULT NULL
)
RETURNS TABLE (
    id UUID,
    report_run_id UUID,
    insurance_name TEXT,
    insurance_group TEXT,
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
        rr.id as report_run_id,
        COALESCE(i.name, r.insurance_group) as insurance_name,
        r.insurance_group,
        r.date_from,
        r.date_to,
        r.visits,
        r.avg_days_visit_to_batch,
        r.avg_days_batch_to_payment,
        r.complete_visits_without_payment,
        rr.imported_at
    FROM rpt_billing_efficiency r
    JOIN report_runs rr ON r.report_run_id = rr.id
    LEFT JOIN insurances i ON r.insurance_id = i.id
    WHERE 
        (p_date_from IS NULL OR r.date_from >= p_date_from)
        AND (p_date_to IS NULL OR r.date_to <= p_date_to)
        AND (p_facility IS NULL OR rr.facility ILIKE '%' || p_facility || '%')
        AND (p_insurance IS NULL OR COALESCE(i.name, r.insurance_group) ILIKE '%' || p_insurance || '%')
    ORDER BY rr.imported_at DESC, insurance_name;
END;
$$ LANGUAGE plpgsql STABLE;

