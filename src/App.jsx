import { BrowserRouter as Router, Routes, Route, Link, useLocation } from 'react-router-dom'
import Dashboard from './pages/Dashboard'
import BillingEfficiency from './pages/BillingEfficiency'
import Import from './pages/Import'
import './App.css'

function Navigation() {
  const location = useLocation()

  const navLinkStyle = (isActive) => ({
    padding: '0.75rem 1.5rem',
    textDecoration: 'none',
    color: isActive ? '#007bff' : '#666',
    borderBottom: isActive ? '2px solid #007bff' : '2px solid transparent',
    fontWeight: isActive ? '600' : '400',
    transition: 'all 0.2s'
  })

  return (
    <nav style={{
      backgroundColor: 'white',
      borderBottom: '1px solid #e0e0e0',
      marginBottom: '2rem',
      boxShadow: '0 2px 4px rgba(0,0,0,0.05)'
    }}>
      <div style={{
        maxWidth: '1400px',
        margin: '0 auto',
        display: 'flex',
        gap: '1rem',
        padding: '0 2rem'
      }}>
        <Link
          to="/"
          style={navLinkStyle(location.pathname === '/' || location.pathname === '/dashboard')}
        >
          Dashboard
        </Link>
        <Link
          to="/billing-efficiency"
          style={navLinkStyle(location.pathname === '/billing-efficiency')}
        >
          Billing Efficiency
        </Link>
        <Link
          to="/import"
          style={navLinkStyle(location.pathname === '/import')}
        >
          Import
        </Link>
      </div>
    </nav>
  )
}

function App() {
  return (
    <Router>
      <div style={{ minHeight: '100vh', backgroundColor: '#f5f5f5' }}>
        <Navigation />
        <Routes>
          <Route path="/" element={<Dashboard />} />
          <Route path="/dashboard" element={<Dashboard />} />
          <Route path="/billing-efficiency" element={<BillingEfficiency />} />
          <Route path="/import" element={<Import />} />
        </Routes>
      </div>
    </Router>
  )
}

export default App
