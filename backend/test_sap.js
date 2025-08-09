const fetch = require('node-fetch');

async function testSAPLogin() {
    try {
        const response = await fetch('http://localhost:3000/api/auth/sap-login', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({
                userId: '00000001',
                password: '123'
            })
        });

        const result = await response.json();
        console.log('Response Status:', response.status);
        console.log('Response Data:', JSON.stringify(result, null, 2));
    } catch (error) {
        console.error('Error:', error.message);
    }
}

testSAPLogin();
