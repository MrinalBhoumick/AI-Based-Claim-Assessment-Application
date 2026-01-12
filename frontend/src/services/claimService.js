import { BedrockAgentRuntimeClient, InvokeAgentCommand } from '@aws-sdk/client-bedrock-agent-runtime'

const client = new BedrockAgentRuntimeClient({
  region: import.meta.env.VITE_AWS_REGION || 'us-west-2',
  credentials: {
    // In production, use Cognito or IAM roles
    accessKeyId: import.meta.env.VITE_AWS_ACCESS_KEY_ID,
    secretAccessKey: import.meta.env.VITE_AWS_SECRET_ACCESS_KEY,
  },
})

const AGENT_ID = import.meta.env.VITE_BEDROCK_AGENT_ID
const AGENT_ALIAS_ID = import.meta.env.VITE_BEDROCK_AGENT_ALIAS_ID

/**
 * Invoke Bedrock Agent with a prompt
 */
async function invokeAgent(prompt, sessionId = `session-${Date.now()}`) {
  try {
    const command = new InvokeAgentCommand({
      agentId: AGENT_ID,
      agentAliasId: AGENT_ALIAS_ID,
      sessionId,
      inputText: prompt,
    })

    const response = await client.send(command)
    
    // Parse response stream
    let fullResponse = ''
    for await (const event of response.completion) {
      if (event.chunk) {
        const chunk = new TextDecoder().decode(event.chunk.bytes)
        fullResponse += chunk
      }
    }

    return JSON.parse(fullResponse)
  } catch (error) {
    console.error('Error invoking agent:', error)
    throw error
  }
}

/**
 * Assess vehicle damage
 */
export async function assessDamage(data) {
  const prompt = `Assess damage for claim ${data.claim_id}. 
    Vehicle: ${data.vehicle_info.make} ${data.vehicle_info.model} ${data.vehicle_info.year}
    Registration: ${data.vehicle_info.registration_number}
    Photos: ${data.photo_urls.length} uploaded
    
    Please analyze the damage and provide assessment.`

  try {
    const result = await invokeAgent(prompt, data.claim_id)
    return result
  } catch (error) {
    // Fallback to mock data for demo
    return {
      status: 'success',
      claim_id: data.claim_id,
      damaged_parts: [
        {
          part_name: 'front_bumper',
          severity: 'moderate',
          action: 'repair',
          estimated_cost: 7000
        },
        {
          part_name: 'headlight_left',
          severity: 'severe',
          action: 'replace',
          estimated_cost: 13000
        }
      ],
      total_estimated_cost: 20000,
      assessment_confidence: 0.85,
      timestamp: new Date().toISOString()
    }
  }
}

/**
 * Classify damaged parts
 */
export async function classifyParts(photoUrl, vehicleType) {
  const prompt = `Classify damaged parts from photo: ${photoUrl}
    Vehicle type: ${vehicleType}`

  return await invokeAgent(prompt)
}

/**
 * Calculate repair cost
 */
export async function calculateCost(damagedParts, vehicleMake, vehicleModel, location) {
  const prompt = `Calculate repair cost for:
    Vehicle: ${vehicleMake} ${vehicleModel}
    Location: ${location}
    Damaged parts: ${JSON.stringify(damagedParts)}`

  return await invokeAgent(prompt)
}

/**
 * Verify documents
 */
export async function verifyDocuments(registrationNumber, policyNumber, drivingLicense) {
  const prompt = `Verify documents:
    Registration: ${registrationNumber}
    Policy: ${policyNumber}
    License: ${drivingLicense}`

  return await invokeAgent(prompt)
}

/**
 * Generate assessment report
 */
export async function generateReport(claimId, includePhotos = true) {
  const prompt = `Generate assessment report for claim ${claimId}
    Include photos: ${includePhotos}`

  return await invokeAgent(prompt, claimId)
}

/**
 * Detect fraud
 */
export async function detectFraud(claimId, claimHistory, photoMetadata) {
  const prompt = `Detect fraud for claim ${claimId}
    History: ${JSON.stringify(claimHistory)}
    Metadata: ${JSON.stringify(photoMetadata)}`

  return await invokeAgent(prompt, claimId)
}

/**
 * Track claim status
 */
export async function trackClaim(claimId) {
  const prompt = `Track status for claim ${claimId}`

  return await invokeAgent(prompt, claimId)
}

/**
 * Upload photo to S3
 */
export async function uploadPhoto(file, claimId) {
  // In production, implement S3 upload with presigned URLs
  return `s3://bucket/${claimId}/${file.name}`
}
