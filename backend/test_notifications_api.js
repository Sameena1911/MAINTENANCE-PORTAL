const http = require('http');

const options = {
  hostname: 'localhost',
  port: 3001,
  path: '/api/notifications',
  method: 'GET',
  headers: {
    'Content-Type': 'application/json'
  }
};

console.log('Testing notifications endpoint...');

const req = http.request(options, (res) => {
  console.log(`Status Code: ${res.statusCode}`);
  
  let data = '';
  res.on('data', (chunk) => {
    data += chunk;
  });
  
  res.on('end', () => {
    console.log('\n=== Notifications Response ===');
    try {
      const response = JSON.parse(data);
      console.log('Success! Number of notifications:', Array.isArray(response) ? response.length : 'Not an array');
    } catch (e) {
      console.log('Raw response:', data.substring(0, 500));
    }
  });
});

req.on('error', (error) => {
  console.error('Error:', error.message);
});

req.end();
