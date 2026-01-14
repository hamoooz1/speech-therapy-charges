# Speech Therapy Metrics Dashboard

A reporting warehouse and dashboard built on Supabase (Postgres) for aggregating metrics from EMR PDF reports. **No PHI/PII is stored** - only aggregated metrics.

## Features

- **Dashboard**: View KPIs, charges, collections, and breakdowns by facility and insurance
- **Billing Efficiency**: Track visit-to-batch and batch-to-payment metrics
- **Import**: UI for importing PDF reports (parsing to be implemented server-side)
- **Idempotent Imports**: SHA256-based deduplication prevents duplicate data

## Reports Supported

1. **Average Charges and Collections by Primary Insurance**
   - Date range, facility, insurance name
   - Visits, charges, payments/writeoffs by payer bucket (Primary/Secondary/Tertiary/Other/Patient)
   - Primary % collected

2. **Billing Efficiency**
   - Date range, insurance group/name
   - Visits, avg days visit→batch, avg days batch→payment
   - Complete visits without payment

3. **Charges by Rendering Provider**
   - Flexible schema with JSONB for additional metrics
   - Supports ST (per-visit) and OT (unit-based) disciplines

## Setup

### Prerequisites

- Node.js 18+ and npm
- Supabase account and project
- PostgreSQL database (via Supabase)

### 1. Install Dependencies

```bash
npm install
```

### 2. Configure Environment Variables

Create a `.env` file in the project root with your Supabase credentials:

```bash
# Create .env file
touch .env
```

Edit `.env`:
```
VITE_SUPABASE_URL=https://your-project-ref.supabase.co
VITE_SUPABASE_ANON_KEY=your-anon-key
```

**IMPORTANT**: 
- The URL format should be: `https://[project-ref].supabase.co`
- Example: `https://abcdefghijklmnop.supabase.co`
- **DO NOT** use: `https://supabase.com/dashboard/project/...` (this is the dashboard URL, not the API URL)

Get these values from your Supabase project settings:
1. Go to https://app.supabase.com/project/_/settings/api
2. Copy the **Project URL** (not the dashboard URL)
3. Copy the **anon/public** key

### 3. Run Database Migrations ⚠️ **REQUIRED**

**You must run the SQL migrations before the app will work!** The 404 errors you're seeing mean the database functions don't exist yet.

#### Option A: Supabase Dashboard (Easiest)

1. Go to your Supabase project: https://app.supabase.com/project/mftybxzrjeggbeptkxxw
2. Click **SQL Editor** in the left sidebar
3. Run each migration file **in order** (create a new query for each):

   **Migration 1 - Schema:**
   - Click **New Query**
   - Open `supabase/migrations/001_init.sql` and copy ALL contents
   - Paste into SQL Editor
   - Click **Run** (or Ctrl+Enter)
   - Wait for "Success. No rows returned"

   **Migration 2 - Views & Functions:**
   - Click **New Query** (or clear editor)
   - Open `supabase/migrations/002_views_functions.sql` and copy ALL contents
   - Paste into SQL Editor
   - Click **Run**
   - Wait for "Success. No rows returned"

   **Migration 3 - RLS Policies:**
   - Click **New Query** (or clear editor)
   - Open `supabase/migrations/003_rls.sql` and copy ALL contents
   - Paste into SQL Editor
   - Click **Run**
   - Wait for "Success. No rows returned"

4. **Verify functions exist:**
   - Run this query in SQL Editor:
   ```sql
   SELECT routine_name 
   FROM information_schema.routines 
   WHERE routine_schema = 'public' 
     AND routine_name LIKE 'get_%';
   ```
   - You should see: `get_billing_efficiency`, `get_kpi_summary`, `get_summary_by_facility`, `get_summary_by_insurance`

#### Option B: Supabase CLI

```bash
# Install Supabase CLI if you haven't already
npm install -g supabase

# Link to your project
supabase link --project-ref mftybxzrjeggbeptkxxw

# Run migrations
supabase db push
```

**See `SETUP_INSTRUCTIONS.md` for detailed step-by-step guide.**

### 4. Start Development Server

```bash
npm run dev
```

The app will be available at `http://localhost:5173`

## Project Structure

```
├── supabase/
│   └── migrations/
│       ├── 001_init.sql          # Schema: tables, indexes, helper functions
│       ├── 002_views_functions.sql # Dashboard views and query functions
│       └── 003_rls.sql            # Row Level Security policies
├── src/
│   ├── lib/
│   │   └── supabaseClient.js     # Supabase client configuration
│   ├── components/
│   │   ├── Filters.jsx            # Date/facility/insurance filters
│   │   ├── KpiCard.jsx            # KPI display card
│   │   └── DataTable.jsx          # Reusable data table
│   ├── pages/
│   │   ├── Dashboard.jsx         # Main dashboard with KPIs and tables
│   │   ├── BillingEfficiency.jsx # Billing efficiency report view
│   │   └── Import.jsx            # Import page (UI only)
│   ├── App.jsx                    # Main app with routing
│   └── main.jsx                   # Entry point
└── .env.example                   # Environment variables template
```

## Database Schema

### Core Tables

- **report_runs**: Tracks each import with SHA256 hash for deduplication
- **facilities**: Normalized facility/clinic names
- **insurances**: Normalized insurance/payer names
- **providers**: Normalized provider names

### Report Tables

- **rpt_avg_charges_collections**: Average charges and collections metrics
- **rpt_billing_efficiency**: Billing efficiency metrics
- **rpt_charges_by_provider**: Provider-level charges (flexible schema)

### Deduplication Strategy

Each fact table row includes:
- **Unique constraint**: Based on `report_run_id` + dimension keys + date range
- **row_hash**: SHA256 hash of normalized row fields for change detection
- **ON CONFLICT DO UPDATE**: Safe idempotent upserts

## Deduplication Verification Checklist

To verify deduplication works correctly:

1. **Import same PDF twice**:
   - First import should succeed
   - Second import should update existing rows (not create duplicates)
   - Check `report_runs` table: should have unique constraint preventing duplicate entries

2. **Check unique keys**:
   - `rpt_avg_charges_collections`: `(report_run_id, facility_id, insurance_id, date_from, date_to)`
   - `rpt_billing_efficiency`: `(report_run_id, insurance_group, date_from, date_to)`
   - `rpt_charges_by_provider`: `(report_run_id, facility_id, provider_id, date_from, date_to, provider_name)`

3. **Verify row_hash**:
   - Same data should produce same hash
   - Changed data should produce different hash
   - Updates should preserve `updated_at` timestamp

4. **Test edge cases**:
   - NULL facility_id (connection totals)
   - Same date range, different facilities
   - Same facility, overlapping date ranges

## Security

- **RLS Enabled**: All tables have Row Level Security
- **Read-only for anon**: Dashboard users can only SELECT
- **No write access**: Imports must be done server-side with service role key
- **No PHI**: Schema designed to only store aggregated metrics

## Development

### Available Scripts

- `npm run dev` - Start development server
- `npm run build` - Build for production
- `npm run preview` - Preview production build
- `npm run lint` - Run ESLint

### Adding New Reports

1. Add report type to `report_runs.report_type` CHECK constraint
2. Create new table in `001_init.sql`
3. Add RLS policy in `003_rls.sql`
4. Create view/function in `002_views_functions.sql` if needed
5. Add import UI in `src/pages/Import.jsx`

## License

Private project - All rights reserved
