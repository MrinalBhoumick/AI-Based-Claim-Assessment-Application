import { useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { Search, AlertCircle } from 'lucide-react'

export default function TrackClaimPage() {
  const navigate = useNavigate()
  const [claimId, setClaimId] = useState('')
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState(null)

  const handleSubmit = async (e) => {
    e.preventDefault()
    setLoading(true)
    setError(null)

    try {
      // In production, call API to fetch claim details
      // For now, navigate to claim details page
      navigate(`/claim/${claimId}`)
    } catch (err) {
      setError('Claim not found. Please check the claim ID and try again.')
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="max-w-2xl mx-auto">
      <div className="card">
        <h1 className="text-3xl font-bold mb-6">Track Your Claim</h1>
        
        <form onSubmit={handleSubmit} className="space-y-6">
          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Claim ID
            </label>
            <input
              type="text"
              value={claimId}
              onChange={(e) => setClaimId(e.target.value)}
              className="input-field"
              placeholder="e.g., CLM-1234567890"
              required
            />
            <p className="mt-2 text-sm text-gray-500">
              Enter your claim ID to track the status
            </p>
          </div>

          {error && (
            <div className="bg-red-50 border border-red-200 rounded-lg p-4">
              <div className="flex items-center">
                <AlertCircle className="h-5 w-5 text-red-600 mr-2" />
                <p className="text-red-800">{error}</p>
              </div>
            </div>
          )}

          <button
            type="submit"
            className="btn-primary w-full flex items-center justify-center"
            disabled={loading}
          >
            {loading ? (
              <>
                <div className="animate-spin rounded-full h-5 w-5 border-b-2 border-white mr-2"></div>
                Searching...
              </>
            ) : (
              <>
                <Search className="h-5 w-5 mr-2" />
                Track Claim
              </>
            )}
          </button>
        </form>

        <div className="mt-8 pt-8 border-t border-gray-200">
          <h2 className="font-semibold mb-4">Need Help?</h2>
          <p className="text-gray-600 mb-4">
            If you don't have your claim ID or need assistance, please contact our support team.
          </p>
          <div className="space-y-2 text-sm">
            <p className="text-gray-600">
              📞 Phone: 1800-XXX-XXXX (24/7)
            </p>
            <p className="text-gray-600">
              📧 Email: support@vehicleinsurance.com
            </p>
          </div>
        </div>
      </div>
    </div>
  )
}
