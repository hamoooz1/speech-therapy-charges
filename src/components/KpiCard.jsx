export default function KpiCard({ title, value, subtitle, format = 'number' }) {
  const formatValue = (val) => {
    if (val === null || val === undefined) return 'N/A'
    
    if (format === 'currency') {
      return new Intl.NumberFormat('en-US', {
        style: 'currency',
        currency: 'USD',
        minimumFractionDigits: 2
      }).format(val)
    }
    
    if (format === 'percentage') {
      return `${Number(val).toFixed(2)}%`
    }
    
    if (format === 'number') {
      return new Intl.NumberFormat('en-US').format(val)
    }
    
    return val
  }

  return (
    <div style={{
      backgroundColor: 'white',
      padding: '1.5rem',
      borderRadius: '8px',
      boxShadow: '0 2px 4px rgba(0,0,0,0.1)',
      border: '1px solid #e0e0e0'
    }}>
      <div style={{
        fontSize: '0.875rem',
        color: '#666',
        marginBottom: '0.5rem',
        fontWeight: '500'
      }}>
        {title}
      </div>
      <div style={{
        fontSize: '2rem',
        fontWeight: 'bold',
        color: '#333',
        marginBottom: '0.25rem'
      }}>
        {formatValue(value)}
      </div>
      {subtitle && (
        <div style={{
          fontSize: '0.75rem',
          color: '#999'
        }}>
          {subtitle}
        </div>
      )}
    </div>
  )
}

