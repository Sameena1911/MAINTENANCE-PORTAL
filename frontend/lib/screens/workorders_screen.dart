import 'package:flutter/material.dart';
import '../services/workorder_service.dart';

class WorkOrdersScreen extends StatefulWidget {
  const WorkOrdersScreen({super.key});

  @override
  State<WorkOrdersScreen> createState() => _WorkOrdersScreenState();
}

class _WorkOrdersScreenState extends State<WorkOrdersScreen> {
  List<dynamic> workOrders = [];
  List<dynamic> filteredWorkOrders = [];
  bool isLoading = true;
  String sortBy = 'createdDate'; // createdDate, orderNumber, description, status
  bool sortAscending = false; // false = newest first
  String filterStatus = 'all'; // all, created, released, confirmed, finished, closed
  String filterType = 'all'; // all, PM01, PM02

  @override
  void initState() {
    super.initState();
    _loadWorkOrders();
  }

  Future<void> _loadWorkOrders() async {
    try {
      setState(() => isLoading = true);
      final data = await WorkOrderService.getWorkOrders();
      setState(() {
        workOrders = data;
        _applyFiltersAndSort();
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load work orders: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _applyFiltersAndSort() {
    filteredWorkOrders = List.from(workOrders);

    // Apply status filter
    if (filterStatus != 'all') {
      filteredWorkOrders = filteredWorkOrders.where((order) {
        final statusText = (order['statusText'] as String? ?? '').toLowerCase();
        switch (filterStatus) {
          case 'created':
            return statusText.contains('created');
          case 'released':
            return statusText.contains('released');
          case 'confirmed':
            return statusText.contains('confirmed');
          case 'finished':
            return statusText.contains('finished') || statusText.contains('job finished');
          case 'closed':
            return statusText.contains('closed') || statusText.contains('completed');
          default:
            return true;
        }
      }).toList();
    }

    // Apply type filter
    if (filterType != 'all') {
      filteredWorkOrders = filteredWorkOrders.where((order) {
        return order['orderType'] == filterType;
      }).toList();
    }

    // Apply sorting
    filteredWorkOrders.sort((a, b) {
      int comparison = 0;
      
      switch (sortBy) {
        case 'createdDate':
          final dateA = DateTime.tryParse(a['createdDate'] ?? '') ?? DateTime.now();
          final dateB = DateTime.tryParse(b['createdDate'] ?? '') ?? DateTime.now();
          comparison = dateA.compareTo(dateB);
          break;
        case 'orderNumber':
          comparison = (a['orderNumber'] ?? '').compareTo(b['orderNumber'] ?? '');
          break;
        case 'description':
          comparison = (a['description'] ?? '').compareTo(b['description'] ?? '');
          break;
        case 'status':
          comparison = (a['statusText'] ?? '').compareTo(b['statusText'] ?? '');
          break;
      }
      
      return sortAscending ? comparison : -comparison;
    });
  }

  void _resetFilters() {
    setState(() {
      sortBy = 'createdDate';
      sortAscending = false;
      filterStatus = 'all';
      filterType = 'all';
      _applyFiltersAndSort();
    });
  }

  Widget _buildWorkOrderCard(dynamic workOrder) {
    final statusText = workOrder['statusText'] ?? 'Unknown';
    final statusColor = _getStatusColor(statusText);
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      child: InkWell(
        onTap: () => _showWorkOrderDetails(workOrder),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Order #${workOrder['orderNumber'] ?? 'N/A'}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1565C0),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: statusColor),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                workOrder['description'] ?? 'No description',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.category, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    'Type: ${workOrder['orderType'] ?? 'N/A'}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                  const Spacer(),
                  Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    _formatDate(workOrder['createdDate']),
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    final lowerStatus = status.toLowerCase();
    if (lowerStatus.contains('created')) return Colors.blue;
    if (lowerStatus.contains('released')) return Colors.green;
    if (lowerStatus.contains('confirmed')) return Colors.orange;
    if (lowerStatus.contains('finished') || lowerStatus.contains('job finished')) return Colors.purple;
    if (lowerStatus.contains('closed') || lowerStatus.contains('completed')) return Colors.grey;
    return Colors.blueGrey;
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'N/A';
    }
  }

  void _showWorkOrderDetails(dynamic workOrder) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Work Order #${workOrder['orderNumber'] ?? 'N/A'}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Description', workOrder['description'] ?? 'N/A'),
              _buildDetailRow('Order Type', workOrder['orderType'] ?? 'N/A'),
              _buildDetailRow('Plant', workOrder['plant'] ?? 'N/A'),
              _buildDetailRow('Object Number', workOrder['objectNumber'] ?? 'N/A'),
              _buildDetailRow('Status', workOrder['statusText'] ?? 'N/A'),
              _buildDetailRow('System Status', workOrder['systemStatus'] ?? 'N/A'),
              _buildDetailRow('Created Date', _formatDate(workOrder['createdDate'])),
              _buildDetailRow('Routing Number', workOrder['routingNumber'] ?? 'N/A'),
              _buildDetailRow('Language', workOrder['language'] ?? 'N/A'),
              _buildDetailRow('Order Category', workOrder['orderCategory'] ?? 'N/A'),
              _buildDetailRow('Active', workOrder['active'] == true ? 'Yes' : 'No'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Work Orders', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1565C0),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadWorkOrders,
          ),
        ],
      ),
      body: Column(
        children: [
          // Statistics Header
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF1565C0).withOpacity(0.1),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Total Work Orders: ${filteredWorkOrders.length}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1565C0),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Filter and Sort Controls
          ExpansionTile(
            title: const Text(
              'Filter & Sort Options',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Sort by
                    Row(
                      children: [
                        const Text('Sort by: '),
                        Expanded(
                          child: DropdownButton<String>(
                            value: sortBy,
                            isExpanded: true,
                            onChanged: (value) {
                              setState(() {
                                sortBy = value!;
                                _applyFiltersAndSort();
                              });
                            },
                            items: const [
                              DropdownMenuItem(value: 'createdDate', child: Text('Created Date')),
                              DropdownMenuItem(value: 'orderNumber', child: Text('Order Number')),
                              DropdownMenuItem(value: 'description', child: Text('Description')),
                              DropdownMenuItem(value: 'status', child: Text('Status')),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              sortAscending = !sortAscending;
                              _applyFiltersAndSort();
                            });
                          },
                          icon: Icon(
                            sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Filter by status
                    Row(
                      children: [
                        const Text('Status: '),
                        Expanded(
                          child: DropdownButton<String>(
                            value: filterStatus,
                            isExpanded: true,
                            onChanged: (value) {
                              setState(() {
                                filterStatus = value!;
                                _applyFiltersAndSort();
                              });
                            },
                            items: const [
                              DropdownMenuItem(value: 'all', child: Text('All Status')),
                              DropdownMenuItem(value: 'created', child: Text('Created')),
                              DropdownMenuItem(value: 'released', child: Text('Released')),
                              DropdownMenuItem(value: 'confirmed', child: Text('Confirmed')),
                              DropdownMenuItem(value: 'finished', child: Text('Finished')),
                              DropdownMenuItem(value: 'closed', child: Text('Closed/Completed')),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Filter by type
                    Row(
                      children: [
                        const Text('Type: '),
                        Expanded(
                          child: DropdownButton<String>(
                            value: filterType,
                            isExpanded: true,
                            onChanged: (value) {
                              setState(() {
                                filterType = value!;
                                _applyFiltersAndSort();
                              });
                            },
                            items: const [
                              DropdownMenuItem(value: 'all', child: Text('All Types')),
                              DropdownMenuItem(value: 'PM01', child: Text('PM01')),
                              DropdownMenuItem(value: 'PM02', child: Text('PM02')),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Reset button
                    ElevatedButton(
                      onPressed: _resetFilters,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[300],
                        foregroundColor: Colors.black87,
                      ),
                      child: const Text('Reset Filters'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          // Work Orders List
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredWorkOrders.isEmpty
                    ? const Center(
                        child: Text(
                          'No work orders found',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredWorkOrders.length,
                        itemBuilder: (context, index) {
                          return _buildWorkOrderCard(filteredWorkOrders[index]);
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
