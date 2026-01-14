# Quick Setup Instructions

## Step 1: Run Database Migrations

You need to run the SQL migrations in your Supabase project. Here's how:

### Option A: Using Supabase Dashboard (Recommended)

1. Go to your Supabase project: https://app.supabase.com/project/mftybxzrjeggbeptkxxw
2. Click on **SQL Editor** in the left sidebar
3. Run each migration file **in order**:

#### Migration 1: Schema
1. Click **New Query**
2. Copy the entire contents of `supabase/migrations/001_init.sql`
3. Paste into the SQL Editor
4. Click **Run** (or press Ctrl+Enter)
5. Wait for "Success. No rows returned"

#### Migration 2: Views and Functions
1. Click **New Query** (or clear the editor)
2. Copy the entire contents of `supabase/migrations/002_views_functions.sql`
3. Paste into the SQL Editor
4. Click **Run**
5. Wait for "Success. No rows returned"

#### Migration 3: RLS Policies
1. Click **New Query** (or clear the editor)
2. Copy the entire contents of `supabase/migrations/003_rls.sql`
3. Paste into the SQL Editor
4. Click **Run**
5. Wait for "Success. No rows returned"

### Option B: Using Supabase CLI

If you have the Supabase CLI installed:

```bash
# Link to your project
supabase link --project-ref mftybxzrjeggbeptkxxw

# Run all migrations
supabase db push
```

## Step 2: Verify Migrations

After running the migrations, verify the functions exist:

1. In Supabase Dashboard, go to **SQL Editor**
2. Run this query:

```sql
SELECT 
    routine_name,
    routine_type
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

## Step 3: Test the Functions

Test that the functions work:

```sql
-- Test KPI summary (should return empty result if no data, but no error)
SELECT * FROM get_kpi_summary(NULL, NULL, NULL, NULL);

-- Test billing efficiency
SELECT * FROM get_billing_efficiency(NULL, NULL, NULL, NULL);
```

If these queries run without errors, your migrations are successful!

## Troubleshooting

### Error: "relation does not exist"
- Make sure you ran `001_init.sql` first (creates the tables)

### Error: "function does not exist"
- Make sure you ran `002_views_functions.sql` (creates the functions)

### Error: "permission denied"
- Make sure you ran `003_rls.sql` (grants permissions to anon role)

### Still getting 404 errors?
1. Check that you're using the correct Supabase URL in `.env`
2. Restart your dev server: `npm run dev`
3. Clear browser cache and hard refresh (Ctrl+Shift+R)

## Next Steps

Once migrations are complete:
1. The dashboard should load without 404 errors
2. You can add seed data (optional) using the SQL in `sql/seed.sql` if you want test data
3. Start importing your actual report data

