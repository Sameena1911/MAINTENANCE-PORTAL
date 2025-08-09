const http = require('http');

// SAP endpoint configuration
const sapConfig = {
  hostname: 'AZKTLDS5CP.kcloud.com',
  port: 8000,
  path: '/sap/opu/odata/SAP/ZMP_OG_SRV/ZWORKORDERSet?$filter=Werks%20eq%20%270001%27',
  method: 'GET',
  headers: {
    'Authorization': 'Basic ' + Buffer.from('K901705:Sameena@1911').toString('base64'),
    'Accept': 'application/xml',
    'Content-Type': 'application/xml'
  }
};

console.log('Testing SAP Work Order endpoint...');
console.log('URL:', `http://${sapConfig.hostname}:${sapConfig.port}${sapConfig.path}`);

const req = http.request(sapConfig, (res) => {
  console.log('Status Code:', res.statusCode);
  console.log('Headers:', res.headers);
  
  let data = '';
  res.on('data', (chunk) => {
    data += chunk;
  });
  
  res.on('end', () => {
    console.log('\n=== Response Data ===');
    console.log(data.substring(0, 2000) + (data.length > 2000 ? '...\n[Response truncated]' : ''));
  });
});

req.on('error', (error) => {
  console.error('Error:', error.message);
});

req.end();
