import { useState } from 'react'

export default function Filters({ onFilterChange }) {
  const [dateFrom, setDateFrom] = useState('')
  const [dateTo, setDateTo] = useState('')
  const [facility, setFacility] = useState('')
  const [insurance, setInsurance] = useState('')

  const handleApply = () => {
    onFilterChange({
      dateFrom: dateFrom || null,
      dateTo: dateTo || null,
      facility: facility || null,
      insurance: insurance || null
    })
  }

  const handleClear = () => {
    setDateFrom('')
    setDateTo('')
    setFacility('')
    setInsurance('')
    onFilterChange({
      dateFrom: null,
      dateTo: null,
      facility: null,
      insurance: null
    })
  }

  return (
    <div className="filters-container" style={{
      padding: '1rem',
      backgroundColor: '#f5f5f5',
      borderRadius: '8px',
      marginBottom: '1.5rem',
      display: 'flex',
      flexWrap: 'wrap',
      gap: '1rem',
      alignItems: 'flex-end'
    }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
        <label htmlFor="dateFrom" style={{ fontSize: '0.875rem', fontWeight: '500' }}>
          Date From
        </label>
        <input
          id="dateFrom"
          type="date"
          value={dateFrom}
          onChange={(e) => setDateFrom(e.target.value)}
          style={{
            padding: '0.5rem',
            border: '1px solid #ddd',
            borderRadius: '4px',
            fontSize: '0.875rem'
          }}
        />
      </div>

      <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
        <label htmlFor="dateTo" style={{ fontSize: '0.875rem', fontWeight: '500' }}>
          Date To
        </label>
        <input
          id="dateTo"
          type="date"
          value={dateTo}
          onChange={(e) => setDateTo(e.target.value)}
          style={{
            padding: '0.5rem',
            border: '1px solid #ddd',
            borderRadius: '4px',
            fontSize: '0.875rem'
          }}
        />
      </div>

      <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
        <label htmlFor="facility" style={{ fontSize: '0.875rem', fontWeight: '500' }}>
          Facility
        </label>
        <input
          id="facility"
          type="text"
          value={facility}
          onChange={(e) => setFacility(e.target.value)}
          placeholder="Filter by facility..."
          style={{
            padding: '0.5rem',
            border: '1px solid #ddd',
            borderRadius: '4px',
            fontSize: '0.875rem',
            minWidth: '200px'
          }}
        />
      </div>

      <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
        <label htmlFor="insurance" style={{ fontSize: '0.875rem', fontWeight: '500' }}>
          Insurance
        </label>
        <input
          id="insurance"
          type="text"
          value={insurance}
          onChange={(e) => setInsurance(e.target.value)}
          placeholder="Filter by insurance..."
          style={{
            padding: '0.5rem',
            border: '1px solid #ddd',
            borderRadius: '4px',
            fontSize: '0.875rem',
            minWidth: '200px'
          }}
        />
      </div>

      <div style={{ display: 'flex', gap: '0.5rem' }}>
        <button
          onClick={handleApply}
          style={{
            padding: '0.5rem 1rem',
            backgroundColor: '#007bff',
            color: 'white',
            border: 'none',
            borderRadius: '4px',
            cursor: 'pointer',
            fontSize: '0.875rem',
            fontWeight: '500'
          }}
        >
          Apply Filters
        </button>
        <button
          onClick={handleClear}
          style={{
            padding: '0.5rem 1rem',
            backgroundColor: '#6c757d',
            color: 'white',
            border: 'none',
            borderRadius: '4px',
            cursor: 'pointer',
            fontSize: '0.875rem',
            fontWeight: '500'
          }}
        >
          Clear
        </button>
      </div>
    </div>
  )
}

