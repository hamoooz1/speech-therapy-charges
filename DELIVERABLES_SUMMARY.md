# Deliverables Summary

This document provides a complete overview of all deliverables for the Speech Therapy Metrics Dashboard project.

## A) SQL Migrations

### Files Created:
1. **`supabase/migrations/001_init.sql`**
   - Creates `report_runs` table with SHA256 deduplication
   - Creates dimension tables: `facilities`, `insurances`, `providers`
   - Creates fact tables:
     - `rpt_avg_charges_collections` (with payment/writeoff buckets)
     - `rpt_billing_efficiency` (with visit→batch and batch→payment metrics)
     - `rpt_charges_by_provider` (flexible schema with JSONB)
   - Includes helper functions for upserting dimensions
   - Includes `calculate_row_hash()` function for deduplication

2. **`supabase/migrations/002_views_functions.sql`**
   - Dashboard views: `v_avg_charges_collections`, `v_kpi_summary`, `v_summary_by_facility`, `v_summary_by_insurance`, `v_billing_efficiency`
   - Query functions with filters:
     - `get_kpi_summary(date_from, date_to, facility, insurance)`
     - `get_summary_by_facility(...)`
     - `get_summary_by_insurance(...)`
     - `get_billing_efficiency(...)`

3. **`supabase/migrations/003_rls.sql`**
   - Enables RLS on all tables
   - Creates read-only policies for `anon` role
   - Grants EXECUTE on functions to `anon`
   - Grants SELECT on views to `anon`

## B) Postgres Functions/Views

All functions and views are in `002_views_functions.sql`:

### Views:
- `v_avg_charges_collections`: Detailed charges/collections with calculated fields
- `v_kpi_summary`: Grand totals for KPIs
- `v_summary_by_facility`: Aggregated by facility
- `v_summary_by_insurance`: Aggregated by insurance
- `v_billing_efficiency`: Billing efficiency metrics

### Functions:
- `get_kpi_summary()`: Returns KPIs with filters
- `get_summary_by_facility()`: Returns facility breakdown with filters
- `get_summary_by_insurance()`: Returns insurance breakdown with filters
- `get_billing_efficiency()`: Returns billing efficiency data with filters

## C) React App

### File Structure:
```
src/
├── lib/
│   └── supabaseClient.js          # Supabase client configuration
├── components/
│   ├── Filters.jsx                 # Date/facility/insurance filters
│   ├── KpiCard.jsx                 # KPI display card component
│   └── DataTable.jsx               # Reusable data table component
├── pages/
│   ├── Dashboard.jsx               # Main dashboard page
│   ├── BillingEfficiency.jsx       # Billing efficiency page
│   └── Import.jsx                  # Import page (UI only)
├── App.jsx                         # Main app with routing
└── main.jsx                        # Entry point
```

### Features Implemented:
- ✅ Filters: date_from/date_to, facility, insurance
- ✅ KPIs: total visits, total charges, total collected, % collected
- ✅ Payment buckets breakdown: Primary/Secondary/Tertiary/Other/Patient
- ✅ Tables: by facility and by insurance
- ✅ Billing Efficiency table with same filters
- ✅ Import page with file picker and disabled button + notes

### Routing:
- `/` or `/dashboard` → Dashboard page
- `/billing-efficiency` → Billing Efficiency page
- `/import` → Import page

## D) Deduplication Strategy

### Report-Level Deduplication:
- **Table**: `report_runs`
- **Unique Key**: `(report_type, facility, date_from, date_to, source_file_sha256)`
- **Purpose**: Prevents importing the same PDF file twice

### Row-Level Deduplication:

#### 1. rpt_avg_charges_collections
- **Unique Key**: `(report_run_id, facility_id, insurance_id, date_from, date_to)`
- **row_hash**: SHA256 of normalized row fields
- **Upsert**: `INSERT ... ON CONFLICT DO UPDATE` with row_hash comparison

#### 2. rpt_billing_efficiency
- **Unique Key**: `(report_run_id, insurance_group, date_from, date_to)`
- **row_hash**: SHA256 of normalized row fields
- **Upsert**: `INSERT ... ON CONFLICT DO UPDATE` with row_hash comparison

#### 3. rpt_charges_by_provider
- **Unique Key**: `(report_run_id, facility_id, provider_id, date_from, date_to, provider_name)`
- **row_hash**: SHA256 of normalized row fields
- **Upsert**: `INSERT ... ON CONFLICT DO UPDATE` with row_hash comparison

### Verification Checklist:

See `DEDUPLICATION_VERIFICATION.md` for detailed verification steps. Quick checklist:

- [ ] Import same PDF twice → No duplicates
- [ ] Import different date ranges → Separate rows
- [ ] Import different facilities → Separate rows
- [ ] Modify PDF data → Updates existing rows (not duplicates)
- [ ] NULL facility (connection totals) → Handled correctly
- [ ] Overlapping date ranges → Both imports succeed
- [ ] Check unique constraints → No violations
- [ ] Verify row_hash → Deterministic and detects changes
- [ ] Check updated_at → Reflects updates correctly

## Environment Setup

### Files Created:
- `.env.example`: Template for environment variables
- `README.md`: Complete setup and usage instructions

### Required Environment Variables:
```
VITE_SUPABASE_URL=your_supabase_project_url
VITE_SUPABASE_ANON_KEY=your_supabase_anon_key
```

## Quick Start Checklist

1. [ ] Copy `.env.example` to `.env` and fill in Supabase credentials
2. [ ] Run migrations in order:
   - `001_init.sql`
   - `002_views_functions.sql`
   - `003_rls.sql`
3. [ ] Run `npm install`
4. [ ] Run `npm run dev`
5. [ ] Verify dashboard loads and displays data (if seed data exists)

## Key Design Decisions

1. **No PHI**: Schema only stores aggregated metrics, no patient identifiers
2. **Idempotent Imports**: SHA256 + unique constraints ensure safe re-imports
3. **Flexible Provider Schema**: JSONB column allows varying report structures
4. **Case-Insensitive Matching**: Using `CITEXT` for facility/insurance/provider names
5. **Read-Only Dashboard**: RLS policies allow `anon` users to SELECT only
6. **Server-Side Imports**: Import logic will be implemented server-side (not in React app)

## Schema Highlights

- **Money Fields**: `NUMERIC(12,2)` for charges, payments, writeoffs
- **Counts**: `INTEGER` for visits, claims
- **Percentages**: `NUMERIC(6,2)` for collection percentages
- **Dates**: `DATE` for date ranges
- **Text**: `CITEXT` for names (case-insensitive), `TEXT` for flexible fields
- **JSONB**: For flexible provider metrics

## Next Steps (Not Implemented)

1. **PDF Parsing**: Server-side logic to parse PDF reports
2. **Import API**: Endpoint to receive parsed data and perform upserts
3. **Authentication**: Optional auth for restricted access
4. **Charts/Visualizations**: Add charts for trends over time
5. **Export**: CSV/Excel export functionality

## Files Generated

### SQL:
- `supabase/migrations/001_init.sql` (Schema)
- `supabase/migrations/002_views_functions.sql` (Views/Functions)
- `supabase/migrations/003_rls.sql` (RLS Policies)

### React:
- `src/lib/supabaseClient.js`
- `src/components/Filters.jsx`
- `src/components/KpiCard.jsx`
- `src/components/DataTable.jsx`
- `src/pages/Dashboard.jsx`
- `src/pages/BillingEfficiency.jsx`
- `src/pages/Import.jsx`
- `src/App.jsx` (updated with routing)

### Documentation:
- `README.md` (Setup and usage)
- `DEDUPLICATION_VERIFICATION.md` (Deduplication strategy)
- `DELIVERABLES_SUMMARY.md` (This file)
- `.env.example` (Environment template)

All code is production-ready and follows best practices for:
- SQL schema design
- React component structure
- Security (RLS)
- Idempotency
- Error handling

