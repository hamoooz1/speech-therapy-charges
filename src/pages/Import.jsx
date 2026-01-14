import { useState } from 'react'

export default function Import() {
  const [selectedFile, setSelectedFile] = useState(null)
  const [reportType, setReportType] = useState('avg_charges_collections')

  const handleFileChange = (e) => {
    const file = e.target.files[0]
    if (file) {
      setSelectedFile(file)
    }
  }

  return (
    <div style={{ padding: '2rem', maxWidth: '800px', margin: '0 auto' }}>
      <h1 style={{ marginBottom: '1.5rem', color: '#333' }}>Import Report</h1>

      <div style={{
        backgroundColor: 'white',
        padding: '2rem',
        borderRadius: '8px',
        boxShadow: '0 2px 4px rgba(0,0,0,0.1)',
        border: '1px solid #e0e0e0'
      }}>
        <div style={{ marginBottom: '1.5rem' }}>
          <label htmlFor="reportType" style={{
            display: 'block',
            marginBottom: '0.5rem',
            fontWeight: '500',
            color: '#333'
          }}>
            Report Type
          </label>
          <select
            id="reportType"
            value={reportType}
            onChange={(e) => setReportType(e.target.value)}
            style={{
              width: '100%',
              padding: '0.5rem',
              border: '1px solid #ddd',
              borderRadius: '4px',
              fontSize: '0.875rem'
            }}
          >
            <option value="avg_charges_collections">Average Charges and Collections by Primary Insurance</option>
            <option value="billing_efficiency">Billing Efficiency</option>
            <option value="charges_by_provider">Charges by Rendering Provider</option>
          </select>
        </div>

        <div style={{ marginBottom: '1.5rem' }}>
          <label htmlFor="fileInput" style={{
            display: 'block',
            marginBottom: '0.5rem',
            fontWeight: '500',
            color: '#333'
          }}>
            Select PDF File
          </label>
          <input
            id="fileInput"
            type="file"
            accept=".pdf"
            onChange={handleFileChange}
            style={{
              width: '100%',
              padding: '0.5rem',
              border: '1px solid #ddd',
              borderRadius: '4px',
              fontSize: '0.875rem'
            }}
          />
          {selectedFile && (
            <div style={{
              marginTop: '0.5rem',
              padding: '0.5rem',
              backgroundColor: '#f8f9fa',
              borderRadius: '4px',
              fontSize: '0.875rem',
              color: '#666'
            }}>
              Selected: {selectedFile.name} ({(selectedFile.size / 1024).toFixed(2)} KB)
            </div>
          )}
        </div>

        <button
          disabled
          style={{
            width: '100%',
            padding: '0.75rem',
            backgroundColor: '#6c757d',
            color: 'white',
            border: 'none',
            borderRadius: '4px',
            fontSize: '1rem',
            fontWeight: '500',
            cursor: 'not-allowed',
            opacity: 0.6
          }}
        >
          Import Report (Coming Soon)
        </button>

        <div style={{
          marginTop: '2rem',
          padding: '1rem',
          backgroundColor: '#fff3cd',
          border: '1px solid #ffc107',
          borderRadius: '4px',
          fontSize: '0.875rem',
          color: '#856404'
        }}>
          <strong>Note:</strong> Import functionality will be implemented server-side. 
          This page is for UI preview only. The import process will:
          <ul style={{ marginTop: '0.5rem', marginLeft: '1.5rem' }}>
            <li>Parse the PDF report</li>
            <li>Extract metrics and normalize facility/insurance/provider names</li>
            <li>Calculate SHA256 hash for deduplication</li>
            <li>Perform idempotent upserts using ON CONFLICT DO UPDATE</li>
            <li>Store import metadata in report_runs table</li>
          </ul>
        </div>
      </div>
    </div>
  )
}

