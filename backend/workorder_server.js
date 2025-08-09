const http = require('http');
const url = require('url');
const workorderService = require('./workorder_service');

const server = http.createServer(async (req, res) => {
  // Set CORS headers
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
  
  if (req.method === 'OPTIONS') {
    res.writeHead(200);
    res.end();
    return;
  }

  const parsedUrl = url.parse(req.url, true);
  
  if (req.method === 'GET' && parsedUrl.pathname === '/api/workorders') {
    try {
      console.log('📋 Work order endpoint called');
      console.log('Fetching work orders from SAP...');
      const workOrders = await workorderService.getWorkOrders();
      console.log(`Successfully retrieved ${workOrders.length} work orders`);
      
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify(workOrders));
    } catch (error) {
      console.error('❌ Error fetching work orders:', error.message);
      res.writeHead(500, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: 'Failed to fetch work orders', message: error.message }));
    }
  } else if (req.method === 'GET' && parsedUrl.pathname === '/api/health') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ status: 'OK', message: 'Work Orders API is healthy' }));
  } else {
    res.writeHead(404, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ error: 'Not found' }));
  }
});

const PORT = 3002;
server.listen(PORT, () => {
  console.log(`🚀 Work Orders API Server running on http://localhost:${PORT}`);
  console.log(`📋 Work Orders available at http://localhost:${PORT}/api/workorders`);
  console.log(`📊 Health check available at http://localhost:${PORT}/api/health`);
});
