-- Optional seed data for testing
-- This creates sample data to test the dashboard

-- Sample clinics
INSERT INTO clinics (name) VALUES 
    ('Downtown Clinic'),
    ('North Branch'),
    ('South Branch')
ON CONFLICT (name) DO NOTHING;

-- Sample insurances
INSERT INTO insurances (name) VALUES 
    ('Medicare'),
    ('Medicaid'),
    ('Blue Cross Blue Shield'),
    ('Aetna'),
    ('UnitedHealthcare')
ON CONFLICT (name) DO NOTHING;

-- Sample providers
INSERT INTO providers (name) VALUES 
    ('Dr. Sarah Johnson'),
    ('Dr. Michael Chen'),
    ('Therapist Jane Smith'),
    ('Therapist Bob Williams')
ON CONFLICT (name) DO NOTHING;

-- Sample report import
DO $$
DECLARE
    import_id_val UUID;
    clinic_downtown UUID;
    clinic_north UUID;
    insurance_medicare UUID;
    insurance_bcbs UUID;
    provider_sarah UUID;
    provider_michael UUID;
BEGIN
    -- Get IDs
    SELECT id INTO clinic_downtown FROM clinics WHERE name = 'Downtown Clinic';
    SELECT id INTO clinic_north FROM clinics WHERE name = 'North Branch';
    SELECT id INTO insurance_medicare FROM insurances WHERE name = 'Medicare';
    SELECT id INTO insurance_bcbs FROM insurances WHERE name = 'Blue Cross Blue Shield';
    SELECT id INTO provider_sarah FROM providers WHERE name = 'Dr. Sarah Johnson';
    SELECT id INTO provider_michael FROM providers WHERE name = 'Dr. Michael Chen';

    -- Create sample import for avg_charges_collections
    INSERT INTO report_imports (report_type, start_date, end_date, source_filename)
    VALUES ('avg_charges_collections', '2024-01-01', '2024-01-31', 'sample_avg_jan_2024.tsv')
    RETURNING id INTO import_id_val;

    -- Sample avg charges data
    INSERT INTO rpt_avg_charges_collections (import_id, clinic_id, primary_insurance_id, avg_charge, avg_collection, visit_count)
    VALUES 
        (import_id_val, clinic_downtown, insurance_medicare, 150.00, 142.50, 45),
        (import_id_val, clinic_downtown, insurance_bcbs, 165.00, 158.40, 32),
        (import_id_val, clinic_north, insurance_medicare, 148.00, 140.60, 28)
    ON CONFLICT DO NOTHING;

    -- Create sample import for charges_by_provider
    INSERT INTO report_imports (report_type, start_date, end_date, source_filename)
    VALUES ('charges_by_provider', '2024-01-01', '2024-01-31', 'sample_provider_jan_2024.tsv')
    RETURNING id INTO import_id_val;

    -- Sample provider charges (ST per-visit)
    INSERT INTO rpt_charges_by_provider (import_id, clinic_id, provider_id, insurance_id, discipline, visit_date, total_charges, visit_count, unit_count)
    VALUES 
        (import_id_val, clinic_downtown, provider_sarah, insurance_medicare, 'ST', '2024-01-15', 750.00, 5, NULL),
        (import_id_val, clinic_downtown, provider_michael, insurance_bcbs, 'ST', '2024-01-16', 495.00, 3, NULL)
    ON CONFLICT DO NOTHING;

    -- Sample provider charges (OT unit-based)
    INSERT INTO rpt_charges_by_provider (import_id, clinic_id, provider_id, insurance_id, discipline, visit_date, total_charges, visit_count, unit_count)
    VALUES 
        (import_id_val, clinic_downtown, provider_sarah, insurance_medicare, 'OT', '2024-01-15', 1200.00, 4, 24)
    ON CONFLICT DO NOTHING;

    -- Create sample import for billing_efficiency
    INSERT INTO report_imports (report_type, start_date, end_date, source_filename)
    VALUES ('billing_efficiency', '2024-01-01', '2024-01-31', 'sample_billing_jan_2024.tsv')
    RETURNING id INTO import_id_val;

    -- Sample billing efficiency data
    INSERT INTO rpt_billing_efficiency (import_id, insurance_id, total_charges, total_collections, total_claims)
    VALUES 
        (import_id_val, insurance_medicare, 15000.00, 14250.00, 95),
        (import_id_val, insurance_bcbs, 12000.00, 11520.00, 72)
    ON CONFLICT DO NOTHING;

END $$;

