const express = require('express');
const axios = require('axios');
const xml2js = require('xml2js');

const router = express.Router();

// Plant information endpoint
router.get('/:plantCode', async (req, res) => {
    try {
        const plantCode = req.params.plantCode || '0001';
        const sapUrl = `http://AZKTLDS5CP.kcloud.com:8000/sap/opu/odata/SAP/ZMP_OG_SRV/ZPLANT_ORISet?$filter=Werks eq '${plantCode}'`;
        
        console.log('Fetching plant data from SAP:', sapUrl);
        
        const response = await axios.get(sapUrl, {
            headers: {
                'Authorization': 'Basic ' + Buffer.from('K901705:Sameena@1911').toString('base64'),
                'Accept': 'application/xml',
                'Content-Type': 'application/xml'
            },
            timeout: 10000
        });

        console.log('SAP Plant Response Status:', response.status);
        
        if (response.status === 200) {
            // Parse XML response
            const parser = new xml2js.Parser({ explicitArray: false });
            const result = await parser.parseStringPromise(response.data);
            
            console.log('Parsed plant data:', JSON.stringify(result, null, 2));
            
            // Extract plant information from the parsed XML
            let plantData = null;
            
            if (result && result.feed && result.feed.entry) {
                const entry = Array.isArray(result.feed.entry) ? result.feed.entry[0] : result.feed.entry;
                
                if (entry && entry.content && entry.content['m:properties']) {
                    const properties = entry.content['m:properties'];
                    plantData = {
                        plantCode: properties['d:Werks'] || plantCode,
                        plantName: properties['d:Name1'] || 'Unknown Plant',
                        location: properties['d:Ort01'] || 'Unknown Location',
                        country: properties['d:Land1'] || 'Unknown Country',
                        region: properties['d:Regio'] || 'Unknown Region',
                        street: properties['d:Stras'] || 'Unknown Street',
                        postalCode: properties['d:Pstlz'] || 'Unknown Postal Code',
                        city: properties['d:Ort01'] || 'Unknown City',
                        phone: properties['d:Telf1'] || 'No Phone',
                        fax: properties['d:Telfx'] || 'No Fax',
                        email: properties['d:SmtpAddr'] || 'No Email'
                    };
                }
            }
            
            if (plantData) {
                res.json({
                    success: true,
                    message: 'Plant data retrieved successfully',
                    data: plantData
                });
            } else {
                res.status(404).json({
                    success: false,
                    message: 'No plant data found',
                    data: null
                });
            }
        } else {
            throw new Error(`SAP returned status ${response.status}`);
        }
        
    } catch (error) {
        console.error('Error fetching plant data:', error.message);
        
        if (error.code === 'ECONNREFUSED' || error.code === 'ETIMEDOUT') {
            res.status(503).json({
                success: false,
                message: 'SAP system is not accessible',
                error: error.message
            });
        } else if (error.response) {
            res.status(error.response.status).json({
                success: false,
                message: 'SAP system error',
                error: error.response.statusText
            });
        } else {
            res.status(500).json({
                success: false,
                message: 'Internal server error',
                error: error.message
            });
        }
    }
});

// Test endpoint to check SAP connectivity
router.get('/test-connection', async (req, res) => {
    try {
        const sapUrl = 'http://AZKTLDS5CP.kcloud.com:8000/sap/opu/odata/SAP/ZMP_OG_SRV/ZPLANT_ORISet?$filter=Werks eq \'0001\'';
        
        console.log('Testing SAP connection:', sapUrl);
        
        const response = await axios.get(sapUrl, {
            headers: {
                'Authorization': 'Basic ' + Buffer.from('K901705:Sameena@1911').toString('base64'),
                'Accept': 'application/xml'
            },
            timeout: 10000
        });
        
        res.json({
            success: true,
            message: 'SAP connection successful',
            status: response.status,
            statusText: response.statusText
        });
        
    } catch (error) {
        console.error('SAP connection test failed:', error.message);
        res.status(500).json({
            success: false,
            message: 'SAP connection failed',
            error: error.message
        });
    }
});

module.exports = router;
