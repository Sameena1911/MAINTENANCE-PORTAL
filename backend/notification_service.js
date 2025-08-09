const express = require('express');
const axios = require('axios');
const xml2js = require('xml2js');

const router = express.Router();

// Notification endpoint
router.get('/:plantCode?', async (req, res) => {
    try {
        const plantCode = req.params.plantCode || '0001';
        const sapUrl = `http://AZKTLDS5CP.kcloud.com:8000/sap/opu/odata/sap/ZMP_ODATA_SRV/ZMP_PLANTSet?$filter=Werks eq '${plantCode}'`;
        
        console.log('Fetching notification data from SAP:', sapUrl);
        
        const response = await axios.get(sapUrl, {
            headers: {
                'Authorization': 'Basic ' + Buffer.from('K901705:Sameena@1911').toString('base64'),
                'Accept': 'application/xml',
                'Content-Type': 'application/xml'
            },
            timeout: 10000
        });

        console.log('SAP Notification Response Status:', response.status);
        
        if (response.status === 200) {
            // Parse XML response
            const parser = new xml2js.Parser({ explicitArray: false });
            const result = await parser.parseStringPromise(response.data);
            
            console.log('Parsed notification data:', JSON.stringify(result, null, 2));
            
            // Extract notification information from the parsed XML
            let notifications = [];
            
            if (result && result.feed && result.feed.entry) {
                const entries = Array.isArray(result.feed.entry) ? result.feed.entry : [result.feed.entry];
                
                notifications = entries.map(entry => {
                    if (entry && entry.content && entry.content['m:properties']) {
                        const properties = entry.content['m:properties'];
                        
                        // Only include fields that have actual values (not empty or null)
                        const notification = {};
                        
                        // Core notification fields
                        if (properties['d:Qmnum'] && properties['d:Qmnum'].trim() !== '') {
                            notification.notificationNumber = properties['d:Qmnum'];
                            notification.id = properties['d:Qmnum']; // For UI compatibility
                        }
                        
                        if (properties['d:Qmtxt'] && properties['d:Qmtxt'].trim() !== '') {
                            notification.description = properties['d:Qmtxt'];
                            notification.title = properties['d:Qmtxt']; // For UI compatibility
                        }
                        
                        if (properties['d:Qmart'] && properties['d:Qmart'].trim() !== '') {
                            notification.notificationType = properties['d:Qmart'];
                            notification.category = properties['d:Qmart'];
                        }
                        
                        if (properties['d:Iwerk'] && properties['d:Iwerk'].trim() !== '') {
                            notification.plant = properties['d:Iwerk'];
                        }
                        
                        if (properties['d:Equnr'] && properties['d:Equnr'].trim() !== '') {
                            notification.equipmentNumber = properties['d:Equnr'];
                        }
                        
                        if (properties['d:Priok'] && properties['d:Priok'].trim() !== '') {
                            notification.priorityCode = properties['d:Priok'];
                        }
                        
                        if (properties['d:Priokx'] && properties['d:Priokx'].trim() !== '') {
                            notification.priority = properties['d:Priokx'];
                        }
                        
                        if (properties['d:Swerk'] && properties['d:Swerk'].trim() !== '') {
                            notification.maintenancePlant = properties['d:Swerk'];
                        }
                        
                        if (properties['d:Ausvn'] && properties['d:Ausvn'].trim() !== '') {
                            notification.malfunctionStartDate = properties['d:Ausvn'];
                        }
                        
                        if (properties['d:Auztv'] && properties['d:Auztv'].trim() !== '') {
                            notification.malfunctionStartTime = properties['d:Auztv'];
                        }
                        
                        if (properties['d:Mzeit'] && properties['d:Mzeit'].trim() !== '') {
                            notification.timeOfNotification = properties['d:Mzeit'];
                        }
                        
                        if (properties['d:Qmdat'] && properties['d:Qmdat'].trim() !== '') {
                            notification.notificationDate = properties['d:Qmdat'];
                            notification.date = properties['d:Qmdat']; // For UI compatibility
                        }
                        
                        if (properties['d:Aufnr'] && properties['d:Aufnr'].trim() !== '') {
                            notification.orderNumber = properties['d:Aufnr'];
                        }
                        
                        if (properties['d:Erdat'] && properties['d:Erdat'].trim() !== '') {
                            notification.creationDate = properties['d:Erdat'];
                        }
                        
                        if (properties['d:Artpr'] && properties['d:Artpr'].trim() !== '') {
                            notification.artProcess = properties['d:Artpr'];
                        }
                        
                        // Boolean fields
                        if (properties['d:Inact'] !== undefined) {
                            notification.inactive = properties['d:Inact'] === 'true';
                            notification.status = properties['d:Inact'] === 'true' ? 'Inactive' : 'Active';
                        }
                        
                        if (properties['d:SequI'] !== undefined) {
                            notification.equipmentDataExists = properties['d:SequI'] === 'true';
                        }
                        
                        // Only return notifications with at least a notification number
                        return notification.notificationNumber ? notification : null;
                    }
                    return null;
                }).filter(notification => notification !== null);
            }
            
            if (notifications.length > 0) {
                res.json({
                    success: true,
                    message: 'SAP maintenance notifications retrieved successfully',
                    data: notifications,
                    count: notifications.length
                });
            } else {
                res.status(404).json({
                    success: false,
                    message: 'No maintenance notifications found for the specified plant',
                    data: [],
                    count: 0
                });
            }
        } else {
            throw new Error(`SAP returned status ${response.status}`);
        }
        
    } catch (error) {
        console.error('Error fetching notification data:', error.message);
        
        if (error.code === 'ECONNREFUSED' || error.code === 'ETIMEDOUT') {
            res.status(503).json({
                success: false,
                message: 'SAP system is not accessible',
                error: error.message,
                data: [],
                count: 0
            });
        } else if (error.response) {
            res.status(error.response.status).json({
                success: false,
                message: 'SAP system error',
                error: error.response.statusText,
                data: [],
                count: 0
            });
        } else {
            res.status(500).json({
                success: false,
                message: 'Internal server error',
                error: error.message,
                data: [],
                count: 0
            });
        }
    }
});

// Test endpoint to check SAP connectivity for notifications
router.get('/test/connection', async (req, res) => {
    try {
        const sapUrl = "http://AZKTLDS5CP.kcloud.com:8000/sap/opu/odata/sap/ZMP_ODATA_SRV/ZMP_PLANTSet?$filter=Werks eq '0001'";
        
        console.log('Testing SAP notification connection:', sapUrl);
        
        const response = await axios.get(sapUrl, {
            headers: {
                'Authorization': 'Basic ' + Buffer.from('K901705:Sameena@1911').toString('base64'),
                'Accept': 'application/xml'
            },
            timeout: 10000
        });
        
        res.json({
            success: true,
            message: 'SAP notification connection successful',
            status: response.status,
            statusText: response.statusText,
            dataAvailable: response.data ? true : false
        });
        
    } catch (error) {
        console.error('SAP notification connection test failed:', error.message);
        res.status(500).json({
            success: false,
            message: 'SAP notification connection failed',
            error: error.message
        });
    }
});

module.exports = router;
