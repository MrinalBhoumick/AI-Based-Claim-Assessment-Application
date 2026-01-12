import { useState, useEffect } from 'react'
import { useParams, useLocation } from 'react-router-dom'
import { FileText, Download, AlertTriangle, CheckCircle, Clock } from 'lucide-react'
import { format } from 'date-fns'

export default function ClaimDetailsPage() {
  const { claimId } = useParams()
  const location = useLocation()
  const [claimData, setClaimData] = useState(location.state?.result || null)
  const [loading, setLoading] = useState(!claimData)

  useEffect(() => {
    if (!claimData) {
      // Fetch claim data if not passed via navigation
      // In production, call API here
      setLoading(false)
    }
  }, [claimId, claimData])

  if (loading) {
    return (
      <div className="flex justify-center items-center h-64">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-primary-600"></div>
      </div>
    )
  }

  const getSeverityColor = (severity) => {
    switch (severity) {
      case 'minor': return 'text-green-600 bg-green-50'
      case 'moderate': return 'text-yellow-600 bg-yellow-50'
      case 'severe': return 'text-red-600 bg-red-50'
      default: return 'text-gray-600 bg-gray-50'
    }
  }

  return (
    <div className="max-w-6xl mx-auto space-y-6">
      {/* Header */}
      <div className="card">
        <div className="flex justify-between items-start">
          <div>
            <h1 className="text-3xl font-bold mb-2">Claim #{claimId}</h1>
            <p className="text-gray-600">
              Submitted on {format(new Date(), 'PPP')}
            </p>
          </div>
          <div className="flex items-center space-x-2 px-4 py-2 bg-green-50 text-green-700 rounded-lg">
            <CheckCircle className="h-5 w-5" />
            <span className="font-medium">Assessment Complete</span>
          </div>
        </div>
      </div>

      {/* Assessment Summary */}
      <div className="card">
        <h2 className="text-2xl font-semibold mb-4">Assessment Summary</h2>
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          <div>
            <p className="text-sm text-gray-600 mb-1">Total Estimated Cost</p>
            <p className="text-3xl font-bold text-primary-600">
              ₹{claimData?.total_estimated_cost?.toLocaleString() || '20,000'}
            </p>
          </div>
          <div>
            <p className="text-sm text-gray-600 mb-1">Damaged Parts</p>
            <p className="text-3xl font-bold text-gray-900">
              {claimData?.damaged_parts?.length || 2}
            </p>
          </div>
          <div>
            <p className="text-sm text-gray-600 mb-1">Assessment Confidence</p>
            <p className="text-3xl font-bold text-gray-900">
              {((claimData?.assessment_confidence || 0.85) * 100).toFixed(0)}%
            </p>
          </div>
        </div>
      </div>

      {/* Damaged Parts */}
      <div className="card">
        <h2 className="text-2xl font-semibold mb-4">Damaged Parts</h2>
        <div className="space-y-4">
          {(claimData?.damaged_parts || [
            { part_name: 'Front Bumper', severity: 'moderate', action: 'repair', estimated_cost: 7000 },
            { part_name: 'Left Headlight', severity: 'severe', action: 'replace', estimated_cost: 13000 }
          ]).map((part, index) => (
            <div key={index} className="border border-gray-200 rounded-lg p-4">
              <div className="flex justify-between items-start">
                <div className="flex-1">
                  <h3 className="font-semibold text-lg capitalize">
                    {part.part_name.replace(/_/g, ' ')}
                  </h3>
                  <div className="flex items-center space-x-4 mt-2">
                    <span className={`px-3 py-1 rounded-full text-sm font-medium ${getSeverityColor(part.severity)}`}>
                      {part.severity}
                    </span>
                    <span className="text-sm text-gray-600">
                      Action: <span className="font-medium capitalize">{part.action}</span>
                    </span>
                  </div>
                </div>
                <div className="text-right">
                  <p className="text-2xl font-bold text-gray-900">
                    ₹{part.estimated_cost.toLocaleString()}
                  </p>
                  <p className="text-sm text-gray-600">Estimated Cost</p>
                </div>
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* Timeline */}
      <div className="card">
        <h2 className="text-2xl font-semibold mb-4">Claim Timeline</h2>
        <div className="space-y-4">
          <div className="flex items-start">
            <div className="flex-shrink-0">
              <div className="w-10 h-10 bg-green-100 rounded-full flex items-center justify-center">
                <CheckCircle className="h-5 w-5 text-green-600" />
              </div>
            </div>
            <div className="ml-4 flex-1">
              <p className="font-medium">Claim Submitted</p>
              <p className="text-sm text-gray-600">{format(new Date(), 'PPp')}</p>
            </div>
          </div>

          <div className="flex items-start">
            <div className="flex-shrink-0">
              <div className="w-10 h-10 bg-green-100 rounded-full flex items-center justify-center">
                <CheckCircle className="h-5 w-5 text-green-600" />
              </div>
            </div>
            <div className="ml-4 flex-1">
              <p className="font-medium">Photos Uploaded</p>
              <p className="text-sm text-gray-600">{format(new Date(), 'PPp')}</p>
            </div>
          </div>

          <div className="flex items-start">
            <div className="flex-shrink-0">
              <div className="w-10 h-10 bg-blue-100 rounded-full flex items-center justify-center">
                <Clock className="h-5 w-5 text-blue-600" />
              </div>
            </div>
            <div className="ml-4 flex-1">
              <p className="font-medium">AI Assessment In Progress</p>
              <p className="text-sm text-gray-600">Expected completion in 2 hours</p>
            </div>
          </div>

          <div className="flex items-start opacity-50">
            <div className="flex-shrink-0">
              <div className="w-10 h-10 bg-gray-100 rounded-full flex items-center justify-center">
                <FileText className="h-5 w-5 text-gray-400" />
              </div>
            </div>
            <div className="ml-4 flex-1">
              <p className="font-medium">Report Generation</p>
              <p className="text-sm text-gray-600">Pending</p>
            </div>
          </div>
        </div>
      </div>

      {/* Actions */}
      <div className="card">
        <h2 className="text-2xl font-semibold mb-4">Actions</h2>
        <div className="flex flex-wrap gap-4">
          <button className="btn-primary flex items-center">
            <Download className="h-5 w-5 mr-2" />
            Download Report
          </button>
          <button className="btn-secondary">
            Contact Support
          </button>
        </div>
      </div>
    </div>
  )
}
