const http = require('http');
const xml2js = require('xml2js');

// Function to fetch work orders from SAP
async function getWorkOrders() {
  return new Promise((resolve, reject) => {
    const options = {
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

    const req = http.request(options, (res) => {
      let data = '';
      
      res.on('data', (chunk) => {
        data += chunk;
      });
      
      res.on('end', () => {
        if (res.statusCode === 200) {
          // Parse XML to JSON
          xml2js.parseString(data, { explicitArray: false }, (err, result) => {
            if (err) {
              console.error('Error parsing XML:', err);
              reject(err);
              return;
            }
            
            try {
              const entries = result.feed.entry;
              const workOrders = [];
              
              if (Array.isArray(entries)) {
                entries.forEach(entry => {
                  const properties = entry.content['m:properties'];
                  const workOrder = extractWorkOrderData(properties);
                  if (workOrder) {
                    workOrders.push(workOrder);
                  }
                });
              } else if (entries) {
                // Single entry
                const properties = entries.content['m:properties'];
                const workOrder = extractWorkOrderData(properties);
                if (workOrder) {
                  workOrders.push(workOrder);
                }
              }
              
              console.log(`Successfully fetched ${workOrders.length} work orders from SAP`);
              resolve(workOrders);
            } catch (error) {
              console.error('Error processing work order data:', error);
              reject(error);
            }
          });
        } else {
          console.error(`SAP request failed with status: ${res.statusCode}`);
          reject(new Error(`SAP request failed with status: ${res.statusCode}`));
        }
      });
    });
    
    req.on('error', (error) => {
      console.error('Error fetching work orders from SAP:', error);
      reject(error);
    });
    
    req.end();
  });
}

// Function to extract and clean work order data
function extractWorkOrderData(properties) {
  if (!properties) return null;
  
  const workOrder = {};
  
  // Map SAP fields to clean field names with only actual values
  const fieldMapping = {
    'Werks': 'plant',
    'Aufnr': 'orderNumber',
    'Auart': 'orderType',
    'Objnr': 'objectNumber', 
    'Erdat': 'createdDate',
    'Ktext': 'description',
    'Aufpl': 'routingNumber',
    'Vornr': 'operationNumber',
    'Ltxa1': 'operationText',
    'Arbid': 'workCenter',
    'Stat': 'systemStatus',
    'Txt30': 'statusText',
    'Istat': 'internalStatus',
    'Spras': 'language',
    'Autyp': 'orderCategory'
  };
  
  // Only include fields that have actual values
  Object.keys(fieldMapping).forEach(sapField => {
    const value = properties[`d:${sapField}`];
    if (value && value !== '' && value !== 'N/A' && value !== null && value !== undefined) {
      workOrder[fieldMapping[sapField]] = value;
    }
  });
  
  // Parse dates properly
  if (workOrder.createdDate) {
    try {
      workOrder.createdDate = new Date(workOrder.createdDate).toISOString();
    } catch (e) {
      // Keep original value if parsing fails
    }
  }
  
  // Add computed fields
  workOrder.active = !workOrder.systemStatus || !workOrder.systemStatus.includes('TECO'); // Not technically complete
  
  // Handle missing descriptions - replace with default value
  if (!workOrder.description) {
    workOrder.description = 'Issue in Electrical';
  }
  
  // Ensure we have essential fields
  if (!workOrder.orderNumber) {
    return null;
  }
  
  return workOrder;
}

module.exports = { getWorkOrders };
