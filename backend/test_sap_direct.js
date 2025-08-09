const http = require('http');

// Test SAP connection with Basic Auth
const userId = 'K901705';
const password = 'Sameena@1911';
const encodedPassword = encodeURIComponent(password);
const sapUrl = `http://AZKTLDS5CP.kcloud.com:8000/sap/opu/odata/SAP/ZMP_ODATA_SRV/zmp_loginSet(Pernr='${userId}',Password='${encodedPassword}')`;
const authString = Buffer.from(`${userId}:${password}`).toString('base64');

console.log('Testing SAP connection with Basic Auth...');
console.log('URL:', sapUrl);
console.log('Auth:', `Basic ${authString}`);

const req = http.get(sapUrl, {
    headers: {
        'Accept': 'application/xml,application/json',
        'Authorization': `Basic ${authString}`,
        'User-Agent': 'Node.js Test'
    }
}, (res) => {
    console.log('Status Code:', res.statusCode);
    console.log('Headers:', res.headers);
    
    let data = '';
    res.on('data', (chunk) => {
        data += chunk;
    });
    
    res.on('end', () => {
        console.log('Response Data:', data.substring(0, 1000));
        if (data.includes('<d:Status>S</d:Status>')) {
            console.log('✅ SAP Login SUCCESS - Status S found!');
        } else if (res.statusCode === 200) {
            console.log('✅ SAP Connection SUCCESS - Status 200');
        } else {
            console.log('❌ SAP Login FAILED - Status:', res.statusCode);
        }
    });
});

req.on('error', (error) => {
    console.error('❌ SAP Connection Error:', error.message);
});

req.setTimeout(10000, () => {
    console.error('❌ SAP Connection Timeout');
    req.destroy();
});
