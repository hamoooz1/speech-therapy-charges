# Deduplication Strategy Verification Checklist

This document explains the deduplication strategy and provides a checklist for verifying it works correctly.

## Deduplication Strategy Overview

The system uses a multi-layered approach to ensure idempotent imports:

1. **Report-level deduplication**: `report_runs` table prevents importing the same file twice
2. **Row-level deduplication**: Each fact table has unique constraints based on business keys
3. **Change detection**: `row_hash` field detects when data changes and triggers updates

## Unique Keys by Table

### 1. report_runs
**Unique Constraint**: `(report_type, facility, date_from, date_to, source_file_sha256)`

**Purpose**: Prevents importing the same PDF file multiple times for the same report type, facility, and date range.

**Example**:
- Same PDF imported twice → Second import blocked at report_runs level
- Same PDF, different date range → Allowed (different date range)
- Same PDF, different facility → Allowed (different facility)

### 2. rpt_avg_charges_collections
**Unique Constraint**: `(report_run_id, facility_id, insurance_id, date_from, date_to)`

**Purpose**: Ensures one row per facility+insurance+date range combination per import run.

**Key Fields**:
- `report_run_id`: Links to the import run
- `facility_id`: NULL for connection totals, UUID for specific facility
- `insurance_id`: Primary insurance payer
- `date_from`, `date_to`: Date range for the metrics
- `row_hash`: SHA256 hash of normalized row data

**Upsert Logic**:
```sql
INSERT INTO rpt_avg_charges_collections (...)
VALUES (...)
ON CONFLICT (report_run_id, facility_id, insurance_id, date_from, date_to)
DO UPDATE SET
    visits = EXCLUDED.visits,
    charges = EXCLUDED.charges,
    payments_primary = EXCLUDED.payments_primary,
    -- ... update all fields
    row_hash = EXCLUDED.row_hash,
    updated_at = NOW()
WHERE rpt_avg_charges_collections.row_hash != EXCLUDED.row_hash;
```

### 3. rpt_billing_efficiency
**Unique Constraint**: `(report_run_id, insurance_group, date_from, date_to)`

**Purpose**: One row per insurance group+date range per import run.

**Key Fields**:
- `report_run_id`: Links to the import run
- `insurance_group`: Text field from report (may not be normalized)
- `insurance_id`: Normalized insurance ID if matching found (can be NULL)
- `date_from`, `date_to`: Date range
- `row_hash`: SHA256 hash for change detection

**Note**: Uses `insurance_group` (text) rather than `insurance_id` because reports may contain group names that don't match normalized insurance names exactly.

### 4. rpt_charges_by_provider
**Unique Constraint**: `(report_run_id, facility_id, provider_id, date_from, date_to, provider_name)`

**Purpose**: One row per facility+provider+date range per import run.

**Key Fields**:
- `report_run_id`: Links to the import run
- `facility_id`: Facility UUID (can be NULL)
- `provider_id`: Provider UUID (can be NULL)
- `provider_name`: Raw provider name from report (for cases where normalization fails)
- `date_from`, `date_to`: Date range
- `row_hash`: SHA256 hash for change detection

**Note**: Includes both `provider_id` and `provider_name` because provider names may not always normalize successfully.

## Row Hash Calculation

The `row_hash` is calculated from normalized row fields:

```sql
-- Example for rpt_avg_charges_collections
SELECT calculate_row_hash(ARRAY[
    report_run_id::TEXT,
    COALESCE(facility_id::TEXT, 'NULL'),
    insurance_id::TEXT,
    date_from::TEXT,
    date_to::TEXT,
    visits::TEXT,
    charges::TEXT,
    payments_primary::TEXT,
    payments_secondary::TEXT,
    -- ... all other fields
]) as row_hash
```

**Important**: Fields must be normalized (sorted, consistent formatting) before hashing to ensure deterministic results.

## Verification Checklist

### Test 1: Same PDF Import Twice
- [ ] Import a PDF report
- [ ] Verify data appears in dashboard
- [ ] Import the same PDF again (same file, same date range, same facility)
- [ ] Verify `report_runs` table shows constraint violation or single row
- [ ] Verify fact tables have no duplicate rows
- [ ] Verify `updated_at` timestamp reflects the second import

### Test 2: Different Date Ranges
- [ ] Import PDF for date range 2024-01-01 to 2024-01-31
- [ ] Import same PDF but for date range 2024-02-01 to 2024-02-28
- [ ] Verify both imports create separate rows
- [ ] Verify both appear in dashboard with correct date filters

### Test 3: Different Facilities
- [ ] Import PDF for Facility A
- [ ] Import same PDF structure for Facility B
- [ ] Verify both create separate rows
- [ ] Verify facility filter shows both correctly

### Test 4: Data Changes
- [ ] Import PDF with initial data
- [ ] Modify the PDF (change charges/visits values)
- [ ] Import modified PDF (same file hash will be different, or use different hash)
- [ ] Verify rows are updated (not duplicated)
- [ ] Verify `row_hash` changes
- [ ] Verify `updated_at` timestamp updates

### Test 5: NULL Facility (Connection Totals)
- [ ] Import report with connection-level totals (facility_id = NULL)
- [ ] Verify row is created with facility_id = NULL
- [ ] Import same connection totals again
- [ ] Verify no duplicate (unique constraint handles NULL correctly)
- [ ] Verify dashboard shows "Connection Total" correctly

### Test 6: Overlapping Date Ranges
- [ ] Import PDF for 2024-01-01 to 2024-01-31
- [ ] Import PDF for 2024-01-15 to 2024-02-15 (overlapping)
- [ ] Verify both imports succeed (different date ranges)
- [ ] Verify dashboard filters work correctly

### Test 7: Insurance Group vs Normalized Insurance
- [ ] Import billing efficiency report with insurance_group = "Blue Cross"
- [ ] Verify row created with insurance_group and possibly insurance_id
- [ ] Import same report again
- [ ] Verify no duplicate (unique on insurance_group, not insurance_id)

### Test 8: Provider Name Normalization
- [ ] Import charges by provider with provider_name = "Dr. John Smith"
- [ ] Verify provider normalized to providers table
- [ ] Import same report with provider_name = "Dr. John Smith" (exact match)
- [ ] Verify no duplicate
- [ ] Import with provider_name = "John Smith, MD" (different format)
- [ ] Verify separate row if normalization produces different provider_id

## SQL Queries for Verification

### Check for Duplicates
```sql
-- Check report_runs duplicates
SELECT report_type, facility, date_from, date_to, source_file_sha256, COUNT(*)
FROM report_runs
GROUP BY report_type, facility, date_from, date_to, source_file_sha256
HAVING COUNT(*) > 1;

-- Check rpt_avg_charges_collections duplicates
SELECT report_run_id, facility_id, insurance_id, date_from, date_to, COUNT(*)
FROM rpt_avg_charges_collections
GROUP BY report_run_id, facility_id, insurance_id, date_from, date_to
HAVING COUNT(*) > 1;

-- Check rpt_billing_efficiency duplicates
SELECT report_run_id, insurance_group, date_from, date_to, COUNT(*)
FROM rpt_billing_efficiency
GROUP BY report_run_id, insurance_group, date_from, date_to
HAVING COUNT(*) > 1;

-- Check rpt_charges_by_provider duplicates
SELECT report_run_id, facility_id, provider_id, date_from, date_to, provider_name, COUNT(*)
FROM rpt_charges_by_provider
GROUP BY report_run_id, facility_id, provider_id, date_from, date_to, provider_name
HAVING COUNT(*) > 1;
```

### Verify Row Hashes
```sql
-- Check if row_hash is consistent for same data
SELECT 
    report_run_id,
    facility_id,
    insurance_id,
    date_from,
    date_to,
    COUNT(DISTINCT row_hash) as hash_count
FROM rpt_avg_charges_collections
GROUP BY report_run_id, facility_id, insurance_id, date_from, date_to
HAVING COUNT(DISTINCT row_hash) > 1;
-- Should return 0 rows if hashing is deterministic
```

### Check Update Timestamps
```sql
-- Find rows that were updated (not just created)
SELECT 
    id,
    report_run_id,
    created_at,
    updated_at,
    CASE WHEN created_at != updated_at THEN 'UPDATED' ELSE 'NEW' END as status
FROM rpt_avg_charges_collections
ORDER BY updated_at DESC
LIMIT 20;
```

## Expected Behavior Summary

✅ **Allowed**:
- Same PDF, different date range → Creates new rows
- Same PDF, different facility → Creates new rows
- Same PDF, different report type → Creates new rows
- Modified PDF (different SHA256) → Updates existing rows if business keys match

❌ **Prevented**:
- Same PDF (same SHA256), same report type, same facility, same date range → Blocked at report_runs level
- Duplicate rows with same business keys → Prevented by unique constraints

🔄 **Updated**:
- Same business keys, different data (detected via row_hash) → Row updated, updated_at timestamp changed

## Implementation Notes

When implementing the import logic server-side:

1. **Calculate SHA256** of source PDF/file before processing
2. **Check report_runs** for existing import with same hash
3. **If exists**: Optionally skip or re-process (depending on business logic)
4. **For each row**:
   - Normalize dimension values (facility, insurance, provider)
   - Calculate `row_hash` from normalized row data
   - Use `INSERT ... ON CONFLICT DO UPDATE` with row_hash comparison
   - Only update if `row_hash` differs (data changed)

This ensures:
- **Idempotency**: Same import run multiple times = same result
- **Change detection**: Modified data updates existing rows
- **No duplicates**: Unique constraints prevent data duplication

