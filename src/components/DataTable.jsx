export default function DataTable({ columns, data, loading, emptyMessage = 'No data available' }) {
  if (loading) {
    return (
      <div style={{ padding: '2rem', textAlign: 'center', color: '#666' }}>
        Loading...
      </div>
    )
  }

  if (!data || data.length === 0) {
    return (
      <div style={{ padding: '2rem', textAlign: 'center', color: '#666' }}>
        {emptyMessage}
      </div>
    )
  }

  const formatValue = (value, format) => {
    if (value === null || value === undefined) return 'N/A'
    
    if (format === 'currency') {
      return new Intl.NumberFormat('en-US', {
        style: 'currency',
        currency: 'USD',
        minimumFractionDigits: 2
      }).format(value)
    }
    
    if (format === 'percentage') {
      return `${Number(value).toFixed(2)}%`
    }
    
    if (format === 'number') {
      return new Intl.NumberFormat('en-US').format(value)
    }
    
    return value
  }

  return (
    <div style={{
      overflowX: 'auto',
      backgroundColor: 'white',
      borderRadius: '8px',
      boxShadow: '0 2px 4px rgba(0,0,0,0.1)',
      border: '1px solid #e0e0e0'
    }}>
      <table style={{
        width: '100%',
        borderCollapse: 'collapse',
        fontSize: '0.875rem'
      }}>
        <thead>
          <tr style={{
            backgroundColor: '#f8f9fa',
            borderBottom: '2px solid #dee2e6'
          }}>
            {columns.map((col, idx) => (
              <th
                key={idx}
                style={{
                  padding: '0.75rem',
                  textAlign: col.align || 'left',
                  fontWeight: '600',
                  color: '#495057',
                  fontSize: '0.875rem',
                  textTransform: 'uppercase',
                  letterSpacing: '0.5px'
                }}
              >
                {col.header}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {data.map((row, rowIdx) => (
            <tr
              key={rowIdx}
              style={{
                borderBottom: '1px solid #e9ecef',
                transition: 'background-color 0.15s'
              }}
              onMouseEnter={(e) => e.currentTarget.style.backgroundColor = '#f8f9fa'}
              onMouseLeave={(e) => e.currentTarget.style.backgroundColor = 'transparent'}
            >
              {columns.map((col, colIdx) => (
                <td
                  key={colIdx}
                  style={{
                    padding: '0.75rem',
                    textAlign: col.align || 'left',
                    color: '#212529'
                  }}
                >
                  {col.format
                    ? formatValue(row[col.accessor], col.format)
                    : row[col.accessor] || 'N/A'}
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}

