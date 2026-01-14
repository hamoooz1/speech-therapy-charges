import { useState, useEffect } from 'react'
import { supabase } from '../lib/supabaseClient'
import Filters from '../components/Filters'
import KpiCard from '../components/KpiCard'
import DataTable from '../components/DataTable'

export default function Dashboard() {
  const [filters, setFilters] = useState({
    dateFrom: null,
    dateTo: null,
    facility: null,
    insurance: null
  })
  const [kpis, setKpis] = useState(null)
  const [facilityData, setFacilityData] = useState([])
  const [insuranceData, setInsuranceData] = useState([])
  const [loading, setLoading] = useState(true)

  const loadData = async () => {
    setLoading(true)
    try {
      // Load KPIs
      const { data: kpiData, error: kpiError } = await supabase.rpc('get_kpi_summary', {
        p_date_from: filters.dateFrom,
        p_date_to: filters.dateTo,
        p_facility: filters.facility,
        p_insurance: filters.insurance
      })

      if (kpiError) throw kpiError
      setKpis(kpiData && kpiData.length > 0 ? kpiData[0] : null)

      // Load facility summary
      const { data: facilityDataResult, error: facilityError } = await supabase.rpc('get_summary_by_facility', {
        p_date_from: filters.dateFrom,
        p_date_to: filters.dateTo,
        p_facility: filters.facility,
        p_insurance: filters.insurance
      })

      if (facilityError) throw facilityError
      setFacilityData(facilityDataResult || [])

      // Load insurance summary
      const { data: insuranceDataResult, error: insuranceError } = await supabase.rpc('get_summary_by_insurance', {
        p_date_from: filters.dateFrom,
        p_date_to: filters.dateTo,
        p_facility: filters.facility,
        p_insurance: filters.insurance
      })

      if (insuranceError) throw insuranceError
      setInsuranceData(insuranceDataResult || [])
    } catch (error) {
      console.error('Error loading dashboard data:', error)
      alert('Error loading data: ' + error.message)
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    loadData()
  }, [filters])

  const facilityColumns = [
    { header: 'Facility', accessor: 'facility_name' },
    { header: 'Visits', accessor: 'total_visits', format: 'number', align: 'right' },
    { header: 'Charges', accessor: 'total_charges', format: 'currency', align: 'right' },
    { header: 'Collected', accessor: 'total_collected', format: 'currency', align: 'right' },
    { header: '% Collected', accessor: 'pct_collected', format: 'percentage', align: 'right' }
  ]

  const insuranceColumns = [
    { header: 'Insurance', accessor: 'insurance_name' },
    { header: 'Visits', accessor: 'total_visits', format: 'number', align: 'right' },
    { header: 'Charges', accessor: 'total_charges', format: 'currency', align: 'right' },
    { header: 'Collected', accessor: 'total_collected', format: 'currency', align: 'right' },
    { header: '% Collected', accessor: 'pct_collected', format: 'percentage', align: 'right' }
  ]

  return (
    <div style={{ padding: '2rem', maxWidth: '1400px', margin: '0 auto' }}>
      <h1 style={{ marginBottom: '1.5rem', color: '#333' }}>Dashboard</h1>

      <Filters onFilterChange={setFilters} />

      {/* KPIs */}
      {kpis && (
        <div style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))',
          gap: '1rem',
          marginBottom: '2rem'
        }}>
          <KpiCard
            title="Total Visits"
            value={kpis.total_visits}
            format="number"
          />
          <KpiCard
            title="Total Charges"
            value={kpis.total_charges}
            format="currency"
          />
          <KpiCard
            title="Total Collected"
            value={kpis.total_collected}
            format="currency"
          />
          <KpiCard
            title="% Collected"
            value={kpis.overall_pct_collected}
            format="percentage"
          />
        </div>
      )}

      {/* Payment Buckets */}
      {kpis && (
        <div style={{ marginBottom: '2rem' }}>
          <h2 style={{ marginBottom: '1rem', fontSize: '1.25rem', color: '#333' }}>
            Payments by Payer Bucket
          </h2>
          <div style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(auto-fit, minmax(180px, 1fr))',
            gap: '1rem'
          }}>
            <KpiCard
              title="Primary"
              value={kpis.total_payments_primary}
              format="currency"
            />
            <KpiCard
              title="Secondary"
              value={kpis.total_payments_secondary}
              format="currency"
            />
            <KpiCard
              title="Tertiary"
              value={kpis.total_payments_tertiary}
              format="currency"
            />
            <KpiCard
              title="Other"
              value={kpis.total_payments_other}
              format="currency"
            />
            <KpiCard
              title="Patient"
              value={kpis.total_payments_patient}
              format="currency"
            />
            <KpiCard
              title="Total Writeoffs"
              value={kpis.total_writeoffs}
              format="currency"
            />
          </div>
        </div>
      )}

      {/* Tables */}
      <div style={{ display: 'grid', gap: '2rem', gridTemplateColumns: '1fr 1fr' }}>
        <div>
          <h2 style={{ marginBottom: '1rem', fontSize: '1.25rem', color: '#333' }}>
            Summary by Facility
          </h2>
          <DataTable
            columns={facilityColumns}
            data={facilityData}
            loading={loading}
            emptyMessage="No facility data available"
          />
        </div>

        <div>
          <h2 style={{ marginBottom: '1rem', fontSize: '1.25rem', color: '#333' }}>
            Summary by Insurance
          </h2>
          <DataTable
            columns={insuranceColumns}
            data={insuranceData}
            loading={loading}
            emptyMessage="No insurance data available"
          />
        </div>
      </div>
    </div>
  )
}

