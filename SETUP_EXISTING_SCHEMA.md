# Setup Instructions for Existing Schema

Your database already has the tables set up. You just need to add the functions and RLS policies.

## Step 1: Run Compatibility Functions Migration

1. Go to your Supabase project: https://app.supabase.com/project/mftybxzrjeggbeptkxxw
2. Click **SQL Editor** in the left sidebar
3. Click **New Query**
4. Open `supabase/migrations/004_compatibility_functions.sql` and copy ALL contents
5. Paste into SQL Editor
6. Click **Run** (or press Ctrl+Enter)
7. Wait for "Success. No rows returned"

This creates:
- `get_kpi_summary()` function
- `get_summary_by_facility()` function
- `get_summary_by_insurance()` function
- `get_billing_efficiency()` function
- `v_avg_charges_collections` view

## Step 2: Run RLS Policies Migration

1. Click **New Query** (or clear the editor)
2. Open `supabase/migrations/005_rls_policies.sql` and copy ALL contents
3. Paste into SQL Editor
4. Click **Run**
5. Wait for "Success. No rows returned"

This enables RLS and grants read-only access to `anon` users.

## Step 3: Verify Functions Exist

Run this query in SQL Editor:

```sql
SELECT routine_name 
FROM information_schema.routines 
WHERE routine_schema = 'public' 
  AND routine_name LIKE 'get_%'
ORDER BY routine_name;
```

You should see:
- `get_billing_efficiency`
- `get_kpi_summary`
- `get_summary_by_facility`
- `get_summary_by_insurance`

## Step 4: Test the Functions

Test that the functions work (should return empty results if no data, but no errors):

```sql
-- Test KPI summary
SELECT * FROM get_kpi_summary(NULL, NULL, NULL, NULL);

-- Test billing efficiency
SELECT * FROM get_billing_efficiency(NULL, NULL, NULL, NULL);
```

## Step 5: Restart Your Dev Server

After running the migrations:

```bash
# Stop your current dev server (Ctrl+C)
# Then restart it
npm run dev
```

The dashboard should now work without 404 errors!

## Schema Compatibility Notes

The functions are adapted to work with your existing schema:

- Uses `clinics.clinic_name` (not `facilities.name`)
- Uses `insurances.insurance_name` (not `insurances.name`)
- Uses `providers.provider_name` (not `providers.name`)
- Uses `report_imports` (not `report_runs`)
- Uses `report_imports.uploaded_at` (not `imported_at`)
- Works with your payment structure: `payments`, `writeoffs`, `primary_payments`, etc.
- Uses `rpt_billing_efficiency.visits_without_payment` (not `complete_visits_without_payment`)

## Troubleshooting

### Still getting 404 errors?
1. Make sure you ran both migration files (004 and 005)
2. Verify functions exist using the query above
3. Check that RLS policies were created (check Supabase Dashboard → Authentication → Policies)
4. Restart your dev server

### Functions return empty results?
- This is normal if you don't have data yet
- The functions should return empty arrays, not errors
- Add some test data using your existing import process

