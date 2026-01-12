import { Link } from 'react-router-dom'
import { Car, Clock, Shield, Zap, CheckCircle, TrendingUp } from 'lucide-react'
import logo from '../images/Vehicle-Insurance-Logo.jpg'

export default function HomePage() {
  return (
    <div className="space-y-12">
      {/* Hero Section */}
      <section className="text-center py-12">
        <div className="flex justify-center mb-6">
          <img 
            src={logo} 
            alt="Vehicle Insurance Logo" 
            className="h-24 w-24 object-contain rounded-xl shadow-lg"
          />
        </div>
        <h1 className="text-5xl font-bold text-gray-900 mb-4">
          AI-Powered Vehicle Insurance Claims
        </h1>
        <p className="text-xl text-gray-600 mb-8 max-w-3xl mx-auto">
          Get your vehicle damage assessed in 2 hours with 95% accuracy. 
          No surveyor needed. Available 24/7.
        </p>
        <div className="flex justify-center gap-4">
          <Link to="/new-claim" className="btn-primary">
            File New Claim
          </Link>
          <Link to="/track" className="btn-secondary">
            Track Existing Claim
          </Link>
        </div>
      </section>

      {/* Stats Section */}
      <section className="grid grid-cols-1 md:grid-cols-4 gap-6">
        <div className="card text-center">
          <Clock className="h-12 w-12 text-primary-600 mx-auto mb-3" />
          <h3 className="text-3xl font-bold text-gray-900">2 Hours</h3>
          <p className="text-gray-600">Assessment Time</p>
        </div>
        <div className="card text-center">
          <CheckCircle className="h-12 w-12 text-green-600 mx-auto mb-3" />
          <h3 className="text-3xl font-bold text-gray-900">95%</h3>
          <p className="text-gray-600">Accuracy Rate</p>
        </div>
        <div className="card text-center">
          <TrendingUp className="h-12 w-12 text-blue-600 mx-auto mb-3" />
          <h3 className="text-3xl font-bold text-gray-900">99%</h3>
          <p className="text-gray-600">Cost Savings</p>
        </div>
        <div className="card text-center">
          <Zap className="h-12 w-12 text-yellow-600 mx-auto mb-3" />
          <h3 className="text-3xl font-bold text-gray-900">24/7</h3>
          <p className="text-gray-600">Availability</p>
        </div>
      </section>

      {/* Features Section */}
      <section>
        <h2 className="text-3xl font-bold text-center mb-8">Key Features</h2>
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          <div className="card">
            <Car className="h-10 w-10 text-primary-600 mb-4" />
            <h3 className="text-xl font-semibold mb-2">AI Damage Assessment</h3>
            <p className="text-gray-600">
              Advanced AI analyzes photos to identify damaged parts and assess severity automatically.
            </p>
          </div>
          
          <div className="card">
            <Shield className="h-10 w-10 text-primary-600 mb-4" />
            <h3 className="text-xl font-semibold mb-2">Fraud Detection</h3>
            <p className="text-gray-600">
              Built-in fraud detection algorithms ensure claim authenticity with photo verification.
            </p>
          </div>
          
          <div className="card">
            <Clock className="h-10 w-10 text-primary-600 mb-4" />
            <h3 className="text-xl font-semibold mb-2">Fast Processing</h3>
            <p className="text-gray-600">
              Get assessment reports within 2 hours instead of waiting days for a surveyor.
            </p>
          </div>
        </div>
      </section>

      {/* How It Works */}
      <section className="bg-white rounded-xl shadow-lg p-8">
        <h2 className="text-3xl font-bold text-center mb-8">How It Works</h2>
        <div className="grid grid-cols-1 md:grid-cols-4 gap-6">
          <div className="text-center">
            <div className="w-12 h-12 bg-primary-600 text-white rounded-full flex items-center justify-center text-xl font-bold mx-auto mb-4">
              1
            </div>
            <h3 className="font-semibold mb-2">Upload Photos</h3>
            <p className="text-sm text-gray-600">
              Take real-time photos of vehicle damage using your smartphone
            </p>
          </div>
          
          <div className="text-center">
            <div className="w-12 h-12 bg-primary-600 text-white rounded-full flex items-center justify-center text-xl font-bold mx-auto mb-4">
              2
            </div>
            <h3 className="font-semibold mb-2">AI Analysis</h3>
            <p className="text-sm text-gray-600">
              Our AI identifies damaged parts and calculates repair costs
            </p>
          </div>
          
          <div className="text-center">
            <div className="w-12 h-12 bg-primary-600 text-white rounded-full flex items-center justify-center text-xl font-bold mx-auto mb-4">
              3
            </div>
            <h3 className="font-semibold mb-2">Get Report</h3>
            <p className="text-sm text-gray-600">
              Receive detailed assessment report within 2 hours
            </p>
          </div>
          
          <div className="text-center">
            <div className="w-12 h-12 bg-primary-600 text-white rounded-full flex items-center justify-center text-xl font-bold mx-auto mb-4">
              4
            </div>
            <h3 className="font-semibold mb-2">Track & Settle</h3>
            <p className="text-sm text-gray-600">
              Track your claim status and get settlement in 3 days
            </p>
          </div>
        </div>
      </section>
    </div>
  )
}
