import { useState, useEffect } from 'react'
import { supabase } from '../lib/supabaseClient'
import Filters from '../components/Filters'
import DataTable from '../components/DataTable'

export default function BillingEfficiency() {
  const [filters, setFilters] = useState({
    dateFrom: null,
    dateTo: null,
    facility: null,
    insurance: null
  })
  const [data, setData] = useState([])
  const [loading, setLoading] = useState(true)

  const loadData = async () => {
    setLoading(true)
    try {
      const { data: result, error } = await supabase.rpc('get_billing_efficiency', {
        p_date_from: filters.dateFrom,
        p_date_to: filters.dateTo,
        p_facility: filters.facility,
        p_insurance: filters.insurance
      })

      if (error) throw error
      setData(result || [])
    } catch (error) {
      console.error('Error loading billing efficiency data:', error)
      alert('Error loading data: ' + error.message)
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    loadData()
  }, [filters])

  const columns = [
    { header: 'Insurance', accessor: 'insurance_name' },
    { header: 'Date From', accessor: 'date_from' },
    { header: 'Date To', accessor: 'date_to' },
    { header: 'Visits', accessor: 'visits', format: 'number', align: 'right' },
    { header: 'Avg Days Visit→Batch', accessor: 'avg_days_visit_to_batch', format: 'number', align: 'right' },
    { header: 'Avg Days Batch→Payment', accessor: 'avg_days_batch_to_payment', format: 'number', align: 'right' },
    { header: 'Complete Visits w/o Payment', accessor: 'complete_visits_without_payment', format: 'number', align: 'right' }
  ]

  return (
    <div style={{ padding: '2rem', maxWidth: '1400px', margin: '0 auto' }}>
      <h1 style={{ marginBottom: '1.5rem', color: '#333' }}>Billing Efficiency</h1>

      <Filters onFilterChange={setFilters} />

      <DataTable
        columns={columns}
        data={data}
        loading={loading}
        emptyMessage="No billing efficiency data available"
      />
    </div>
  )
}

