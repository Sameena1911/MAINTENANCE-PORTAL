const http = require('http');

const options = {
  hostname: 'localhost',
  port: 3001,
  path: '/api/workorders',
  method: 'GET',
  headers: {
    'Content-Type': 'application/json'
  }
};

console.log('Testing work order endpoint...');

const req = http.request(options, (res) => {
  console.log(`Status Code: ${res.statusCode}`);
  
  let data = '';
  res.on('data', (chunk) => {
    data += chunk;
  });
  
  res.on('end', () => {
    console.log('\n=== Work Order Response ===');
    try {
      const response = JSON.parse(data);
      console.log('Success! Number of work orders:', Array.isArray(response) ? response.length : 'Not an array');
      console.log('First work order:', JSON.stringify(response[0] || response, null, 2));
    } catch (e) {
      console.log('Raw response:', data);
    }
  });
});

req.on('error', (error) => {
  console.error('Detailed Error:', error);
  console.error('Error Code:', error.code);
  console.error('Error Message:', error.message);
});

req.end();
