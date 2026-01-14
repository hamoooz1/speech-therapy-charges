-- Quick verification script to check if migrations ran successfully
-- Run this in Supabase SQL Editor after running all migrations

-- Check if tables exist
SELECT 
    'Tables' as check_type,
    table_name,
    '✓' as status
FROM information_schema.tables
WHERE table_schema = 'public'
    AND table_name IN (
        'report_runs',
        'facilities',
        'insurances',
        'providers',
        'rpt_avg_charges_collections',
        'rpt_billing_efficiency',
        'rpt_charges_by_provider'
    )
ORDER BY table_name;

-- Check if functions exist
SELECT 
    'Functions' as check_type,
    routine_name as function_name,
    '✓' as status
FROM information_schema.routines
WHERE routine_schema = 'public'
    AND routine_name LIKE 'get_%'
ORDER BY routine_name;

-- Check if views exist
SELECT 
    'Views' as check_type,
    table_name as view_name,
    '✓' as status
FROM information_schema.views
WHERE table_schema = 'public'
    AND table_name LIKE 'v_%'
ORDER BY table_name;

-- Test function calls (should return empty results, not errors)
SELECT 'Testing get_kpi_summary...' as test;
SELECT * FROM get_kpi_summary(NULL, NULL, NULL, NULL) LIMIT 0;

SELECT 'Testing get_billing_efficiency...' as test;
SELECT * FROM get_billing_efficiency(NULL, NULL, NULL, NULL) LIMIT 0;

SELECT 'Testing get_summary_by_facility...' as test;
SELECT * FROM get_summary_by_facility(NULL, NULL, NULL, NULL) LIMIT 0;

SELECT 'Testing get_summary_by_insurance...' as test;
SELECT * FROM get_summary_by_insurance(NULL, NULL, NULL, NULL) LIMIT 0;

SELECT '✓ All migrations verified successfully!' as result;

