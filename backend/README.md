# Maintenance Portal Backend

A simple Node.js backend server for the Maintenance Portal application.

## Features

- Express.js web server
- CORS enabled for frontend connections
- Health check endpoint
- Sample maintenance tasks API
- Development server with nodemon for auto-restart
- Error handling and 404 routes

## Installation

1. Navigate to the backend directory:
   ```bash
   cd backend
   ```

2. Install dependencies:
   ```bash
   npm install
   ```

## Usage

### Development Mode (with nodemon)
```bash
npm run dev
```
This will start the server with nodemon, which automatically restarts when files change.

### Production Mode
```bash
npm start
```
This runs the server with regular Node.js.

## API Endpoints

### Root Endpoint
- **GET** `/` - Welcome message with server status

### Health Check
- **GET** `/api/health` - Server health status and uptime

### Maintenance Tasks
- **GET** `/api/maintenance` - Get sample maintenance tasks

## Server Details

- **Port**: 3000 (default) or environment variable PORT
- **Base URL**: http://localhost:3000

## Environment Variables

- `PORT` - Server port (default: 3000)
- `NODE_ENV` - Environment mode (development/production)

## Project Structure

```
backend/
├── index.js          # Main server file
├── package.json      # NPM dependencies and scripts
├── nodemon.json      # Nodemon configuration
├── .gitignore        # Git ignore rules
└── README.md         # This file
```

## Scripts

- `npm run dev` - Start development server with nodemon
- `npm start` - Start production server
- `npm test` - Run tests (placeholder)

## Dependencies

- **express**: Web framework for Node.js
- **nodemon** (dev): Auto-restart server during development

## CORS Configuration

The server is configured to allow cross-origin requests from any domain. Modify the CORS middleware in `index.js` if you need to restrict access.

## Error Handling

The server includes:
- Global error handling middleware
- 404 route handler for undefined endpoints
- Proper HTTP status codes

## Development

To add new routes or modify existing ones, edit the `index.js` file. The server will automatically restart thanks to nodemon.

## Testing

You can test the API endpoints using:

- **cURL**:
  ```bash
  curl http://localhost:3000
  curl http://localhost:3000/api/health
  curl http://localhost:3000/api/maintenance
  ```

- **Browser**: Navigate to http://localhost:3000 in your web browser

- **Postman** or similar API testing tools
