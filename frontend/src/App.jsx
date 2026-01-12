import { Routes, Route } from 'react-router-dom'
import Layout from './components/Layout'
import HomePage from './pages/HomePage'
import NewClaimPage from './pages/NewClaimPage'
import ClaimDetailsPage from './pages/ClaimDetailsPage'
import DashboardPage from './pages/DashboardPage'
import TrackClaimPage from './pages/TrackClaimPage'

function App() {
  return (
    <Routes>
      <Route path="/" element={<Layout />}>
        <Route index element={<HomePage />} />
        <Route path="new-claim" element={<NewClaimPage />} />
        <Route path="claim/:claimId" element={<ClaimDetailsPage />} />
        <Route path="dashboard" element={<DashboardPage />} />
        <Route path="track" element={<TrackClaimPage />} />
      </Route>
    </Routes>
  )
}

export default App
