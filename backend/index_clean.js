const express = require('express');
const cors = require('cors');
const https = require('https');
const http = require('http');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors({
    origin: ['http://localhost:3000', 'http://localhost:59909', 'http://localhost:*'],
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Origin', 'X-Requested-With', 'Content-Type', 'Accept', 'Authorization'],
    credentials: true
}));

app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Health check endpoint
app.get('/api/health', (req, res) => {
    res.json({ 
        status: 'OK', 
        message: 'Maintenance Portal Backend is healthy',
        timestamp: new Date().toISOString()
    });
});

// Sample API endpoint for maintenance tasks
app.get('/api/maintenance', (req, res) => {
    res.json([
        { id: 1, task: 'Fix air conditioning', status: 'pending', priority: 'high' },
        { id: 2, task: 'Replace light bulbs', status: 'completed', priority: 'low' },
        { id: 3, task: 'Repair elevator', status: 'in-progress', priority: 'critical' }
    ]);
});

// SAP Login endpoint
app.post('/api/auth/sap-login', async (req, res) => {
    try {
        const { userId, password } = req.body;

        if (!userId || !password) {
            return res.status(400).json({
                success: false,
                message: 'User ID and Password are required'
            });
        }

        // SAP OData URL for authentication
        const sapUrl = `http://AZKTLDS5CP.kcloud.com:8000/sap/opu/odata/SAP/ZMP_ODATA_SRV/zmp_loginSet(Pernr='${userId}',Password='${password}')`;
        
        console.log(`Attempting SAP login for user: ${userId}`);
        console.log(`SAP URL: ${sapUrl}`);
        
        // Make request to SAP backend
        const sapResponse = await makeHttpRequest(sapUrl, {
            method: 'GET',
            headers: {
                'Accept': 'application/json',
                'Content-Type': 'application/json'
            }
        });

        console.log(`SAP Response Status: ${sapResponse.statusCode}`);
        console.log(`SAP Response Data: ${sapResponse.data.substring(0, 500)}`);

        if (sapResponse.success) {
            // Parse SAP response
            let sapData;
            try {
                sapData = JSON.parse(sapResponse.data);
                sapData = sapData.d || sapData; // Handle OData format
            } catch (parseError) {
                console.log('Raw SAP response:', sapResponse.data);
                // If JSON parsing fails, create basic user data
                sapData = { Pernr: userId, Status: 'S' };
            }

            // Determine user role based on User ID
            let role = 'user';
            if (userId.startsWith('K9')) {
                role = 'admin';
            } else if (userId.startsWith('K8')) {
                role = 'technician';
            }

            // Create user object
            const user = {
                id: userId,
                email: `${userId.toLowerCase()}@company.com`,
                name: sapData.Ename || sapData.Name || sapData.FullName || `SAP User ${userId}`,
                role: role,
                createdAt: new Date().toISOString(),
                sapData: sapData // Include original SAP data for reference
            };

            // Generate JWT token (you can use a proper JWT library in production)
            const token = `sap_token_${userId}_${Date.now()}`;

            console.log(`SAP login successful for user: ${userId}`);
            
            res.json({
                success: true,
                user: user,
                token: token,
                message: 'Login successful'
            });

        } else {
            console.log(`SAP login failed for user: ${userId}, Status: ${sapResponse.statusCode}`);
            
            if (sapResponse.statusCode === 401) {
                res.status(401).json({
                    success: false,
                    message: 'Invalid credentials. Please check your User ID and Password.'
                });
            } else if (sapResponse.statusCode === 400) {
                res.status(400).json({
                    success: false,
                    message: 'Bad request. Please check your credentials format.'
                });
            } else {
                res.status(500).json({
                    success: false,
                    message: `SAP server error (${sapResponse.statusCode}). Please try again later.`
                });
            }
        }

    } catch (error) {
        console.error('SAP Login Error:', error);
        
        // For testing purposes, provide a fallback when SAP server is unreachable
        if (error.code === 'ETIMEDOUT' || error.code === 'ENOTFOUND') {
            console.log('SAP server unreachable, using test mode for development...');
            
            // Test credentials for development (remove in production)
            const testCredentials = [
                { userId: '00000001', password: '123' },
                { userId: 'K901705', password: 'Sameena@1911' }
            ];
            
            const validCredential = testCredentials.find(
                cred => cred.userId === userId && cred.password === password
            );
            
            if (validCredential) {
                const user = {
                    id: userId,
                    email: `${userId.toLowerCase()}@company.com`,
                    name: `SAP User ${userId}`,
                    role: userId.startsWith('K9') ? 'admin' : userId.startsWith('K8') ? 'technician' : 'user',
                    createdAt: new Date().toISOString()
                };
                
                const token = `test_token_${userId}_${Date.now()}`;
                
                console.log(`Test mode login successful for user: ${userId}`);
                
                return res.json({
                    success: true,
                    user: user,
                    token: token,
                    message: 'Login successful (Test Mode - SAP server unreachable)'
                });
            } else {
                return res.status(401).json({
                    success: false,
                    message: 'Invalid credentials. Please check your User ID and Password.'
                });
            }
        }
        
        res.status(500).json({
            success: false,
            message: 'Network error. Please check your connection and try again.'
        });
    }
});

// Helper function to make HTTP requests
function makeHttpRequest(url, options) {
    return new Promise((resolve, reject) => {
        const urlObj = new URL(url);
        const requestOptions = {
            hostname: urlObj.hostname,
            port: urlObj.port || (urlObj.protocol === 'https:' ? 443 : 80),
            path: urlObj.pathname + urlObj.search,
            method: options.method || 'GET',
            headers: options.headers || {}
        };

        const protocol = urlObj.protocol === 'https:' ? https : http;
        
        const req = protocol.request(requestOptions, (res) => {
            let data = '';
            
            res.on('data', (chunk) => {
                data += chunk;
            });
            
            res.on('end', () => {
                if (res.statusCode >= 200 && res.statusCode < 300) {
                    resolve({
                        success: true,
                        data: data,
                        statusCode: res.statusCode
                    });
                } else {
                    resolve({
                        success: false,
                        data: data,
                        statusCode: res.statusCode
                    });
                }
            });
        });
        
        req.on('error', (error) => {
            reject(error);
        });
        
        if (options.body) {
            req.write(options.body);
        }
        
        req.end();
    });
}

// Test SAP connection endpoint
app.get('/api/test-sap', async (req, res) => {
    try {
        const testUrl = 'http://AZKTLDS5CP.kcloud.com:8000/sap/opu/odata/SAP/ZMP_ODATA_SRV/';
        const response = await makeHttpRequest(testUrl, { method: 'GET' });
        
        res.json({
            success: response.success,
            statusCode: response.statusCode,
            message: response.success ? 'SAP connection successful' : 'SAP connection failed',
            data: response.data.substring(0, 200) + '...' // Show first 200 chars
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Error testing SAP connection',
            error: error.message
        });
    }
});

// Start server
app.listen(PORT, () => {
    console.log(`🚀 Maintenance Portal Backend is running on http://localhost:${PORT}`);
    console.log(`📊 Health check available at http://localhost:${PORT}/api/health`);
    console.log(`🔧 Maintenance API available at http://localhost:${PORT}/api/maintenance`);
});
