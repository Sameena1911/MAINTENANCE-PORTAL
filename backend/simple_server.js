const express = require('express');
const cors = require('cors');

const app = express();

// Middleware
app.use(cors({
    origin: true,
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Origin', 'X-Requested-With', 'Content-Type', 'Accept', 'Authorization'],
    credentials: true
}));

app.use(express.json());

// Test endpoint
app.get('/api/workorders', (req, res) => {
    console.log('Work orders endpoint hit!');
    res.json([
        {
            orderNumber: 'TEST001',
            description: 'Test work order',
            status: 'Created',
            plant: '0001'
        }
    ]);
});

app.get('/api/health', (req, res) => {
    res.json({ status: 'OK' });
});

const PORT = 3003;
app.listen(PORT, () => {
    console.log(`🚀 Simple Work Orders Server running on http://localhost:${PORT}`);
    console.log(`📋 Work Orders available at http://localhost:${PORT}/api/workorders`);
});
