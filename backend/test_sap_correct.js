const http = require('http');

// Test SAP connection with correct auth pattern
const userId = '00000001';           // User login credentials (table entry)
const password = '123';
const sapSystemUser = 'K901705';     // SAP system credentials
const sapSystemPass = 'Sameena@1911';

const sapUrl = `http://AZKTLDS5CP.kcloud.com:8000/sap/opu/odata/SAP/ZMP_ODATA_SRV/zmp_loginSet(Pernr='${userId}',Password='${password}')`;
const authString = Buffer.from(`${sapSystemUser}:${sapSystemPass}`).toString('base64');

console.log('Testing SAP connection with correct auth pattern...');
console.log('URL:', sapUrl);
console.log('User Credentials:', `${userId}/${password}`);
console.log('SAP System Auth:', `${sapSystemUser}/${sapSystemPass}`);
console.log('Basic Auth Header:', `Basic ${authString}`);

const req = http.get(sapUrl, {
    headers: {
        'Accept': 'application/xml,application/json',
        'Authorization': `Basic ${authString}`,
        'User-Agent': 'Node.js Test'
    }
}, (res) => {
    console.log('\n=== SAP Response ===');
    console.log('Status Code:', res.statusCode);
    console.log('Headers:', res.headers);
    
    let data = '';
    res.on('data', (chunk) => {
        data += chunk;
    });
    
    res.on('end', () => {
        console.log('\nResponse Data:');
        console.log(data.substring(0, 1000));
        
        if (data.includes('<d:Status>S</d:Status>')) {
            console.log('\n✅ SAP Login SUCCESS - Status S found!');
            // Extract user details
            const pernrMatch = data.match(/<d:Pernr>([^<]+)<\/d:Pernr>/);
            const enameMatch = data.match(/<d:Ename>([^<]+)<\/d:Ename>/);
            const worksMatch = data.match(/<d:Works>([^<]+)<\/d:Works>/);
            
            console.log('User Details:');
            console.log('  Pernr:', pernrMatch ? pernrMatch[1] : 'N/A');
            console.log('  Name:', enameMatch ? enameMatch[1] : 'N/A');
            console.log('  Works:', worksMatch ? worksMatch[1] : 'N/A');
        } else if (res.statusCode === 200) {
            console.log('\n✅ SAP Connection SUCCESS - Status 200');
        } else {
            console.log('\n❌ SAP Login FAILED - Status:', res.statusCode);
        }
    });
});

req.on('error', (error) => {
    console.error('\n❌ SAP Connection Error:', error.message);
});

req.setTimeout(10000, () => {
    console.error('\n❌ SAP Connection Timeout');
    req.destroy();
});
