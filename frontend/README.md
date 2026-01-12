# Vehicle Insurance Claim Assessment - Frontend

React-based web application for AI-powered vehicle insurance claim processing.

## Features

- 📸 **Photo Upload**: Drag & drop interface for damage photos
- 🤖 **AI Assessment**: Real-time damage analysis using AWS Bedrock
- 📊 **Dashboard**: Analytics and claim tracking
- 📱 **Responsive**: Works on desktop, tablet, and mobile
- 🎨 **Modern UI**: Built with Tailwind CSS

## Tech Stack

- **Framework**: React 18 + Vite
- **Styling**: Tailwind CSS
- **Routing**: React Router v6
- **Charts**: Recharts
- **AWS SDK**: Bedrock Agent Runtime
- **Icons**: Lucide React

## Prerequisites

- Node.js >= 18
- npm or yarn
- AWS Account with Bedrock access

## Installation

```bash
# Install dependencies
npm install

# Copy environment file
cp .env.example .env

# Update .env with your AWS credentials
```

## Environment Variables

Create a `.env` file:

```env
VITE_AWS_REGION=us-west-2
VITE_BEDROCK_AGENT_ID=your-agent-id
VITE_BEDROCK_AGENT_ALIAS_ID=your-agent-alias-id
VITE_AWS_ACCESS_KEY_ID=your-access-key
VITE_AWS_SECRET_ACCESS_KEY=your-secret-key
```

## Development

```bash
# Start development server
npm run dev

# Build for production
npm run build

# Preview production build
npm run preview
```

## Project Structure

```
frontend/
├── src/
│   ├── components/      # Reusable components
│   │   └── Layout.jsx   # Main layout with navigation
│   ├── pages/           # Page components
│   │   ├── HomePage.jsx
│   │   ├── NewClaimPage.jsx
│   │   ├── ClaimDetailsPage.jsx
│   │   ├── TrackClaimPage.jsx
│   │   └── DashboardPage.jsx
│   ├── services/        # API services
│   │   └── claimService.js
│   ├── App.jsx          # Main app component
│   ├── main.jsx         # Entry point
│   └── index.css        # Global styles
├── public/              # Static assets
├── index.html           # HTML template
├── package.json         # Dependencies
├── vite.config.js       # Vite configuration
└── tailwind.config.js   # Tailwind configuration
```

## Pages

### 1. Home Page (`/`)
- Hero section with CTA
- Key features showcase
- Statistics display
- How it works section

### 2. New Claim (`/new-claim`)
- Multi-step form (3 steps)
- Vehicle information input
- Photo upload with drag & drop
- Review and submit

### 3. Claim Details (`/claim/:claimId`)
- Assessment summary
- Damaged parts list
- Cost breakdown
- Timeline tracking
- Download report

### 4. Track Claim (`/track`)
- Search by claim ID
- View claim status
- Contact support

### 5. Dashboard (`/dashboard`)
- Claims statistics
- Charts and analytics
- Recent claims table
- Status distribution

## API Integration

The app integrates with AWS Bedrock Agent Runtime:

```javascript
import { assessDamage } from './services/claimService'

const result = await assessDamage({
  claim_id: 'CLM-123',
  photo_urls: ['s3://...'],
  vehicle_info: {
    make: 'Honda',
    model: 'City',
    year: 2022
  }
})
```

## Deployment

### Option 1: AWS Amplify

```bash
# Install Amplify CLI
npm install -g @aws-amplify/cli

# Initialize Amplify
amplify init

# Add hosting
amplify add hosting

# Deploy
amplify publish
```

### Option 2: S3 + CloudFront

```bash
# Build
npm run build

# Upload to S3
aws s3 sync dist/ s3://your-bucket-name

# Invalidate CloudFront
aws cloudfront create-invalidation --distribution-id YOUR_ID --paths "/*"
```

### Option 3: Docker

```dockerfile
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
RUN npm run build
EXPOSE 3000
CMD ["npm", "run", "preview"]
```

## Security

- ⚠️ **Never commit `.env` file**
- ✅ Use IAM roles in production
- ✅ Implement Cognito for authentication
- ✅ Use presigned URLs for S3 uploads
- ✅ Enable CORS properly
- ✅ Implement rate limiting

## Performance

- Code splitting with React.lazy()
- Image optimization
- Lazy loading for images
- Caching strategies
- CDN for static assets

## Browser Support

- Chrome (latest)
- Firefox (latest)
- Safari (latest)
- Edge (latest)

## Contributing

1. Fork the repository
2. Create feature branch
3. Commit changes
4. Push to branch
5. Create Pull Request

## License

Proprietary - Vehicle Insurance Claim Assessment Platform

## Support

For issues or questions:
- Email: support@vehicleinsurance.com
- Phone: 1800-XXX-XXXX

---

**Built with ❤️ using React + AWS Bedrock**
