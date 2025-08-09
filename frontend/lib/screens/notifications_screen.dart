import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<Map<String, dynamic>> notifications = [];
  List<Map<String, dynamic>> filteredNotifications = [];
  bool isLoading = true;
  String? error;
  
  // Sorting and filtering state
  String sortBy = 'date'; // date, priority, status, equipment
  bool sortAscending = false; // newest first by default
  String filterPriority = 'all'; // all, high, medium, low
  String filterStatus = 'all'; // all, active, inactive

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final data = await NotificationService.getNotifications();
      setState(() {
        notifications = data;
        _applyFiltersAndSort();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = 'Failed to load notifications: $e';
        isLoading = false;
      });
    }
  }

  void _applyFiltersAndSort() {
    List<Map<String, dynamic>> filtered = List.from(notifications);
    
    // Apply priority filter
    if (filterPriority != 'all') {
      filtered = filtered.where((notification) {
        final priority = notification['priority']?.toString().toLowerCase() ?? '';
        final priorityCode = notification['priorityCode']?.toString() ?? '';
        
        switch (filterPriority) {
          case 'high':
            return priority.contains('high') || priority.contains('very high') || 
                   priorityCode == '1' || priorityCode == '2';
          case 'medium':
            return priority.contains('medium') || priorityCode == '3';
          case 'low':
            return priority.contains('low') || priorityCode == '4' || priorityCode == '5';
          default:
            return true;
        }
      }).toList();
    }
    
    // Apply status filter
    if (filterStatus != 'all') {
      filtered = filtered.where((notification) {
        final status = notification['status']?.toString().toLowerCase() ?? 'active';
        final inactive = notification['inactive'] == true;
        
        switch (filterStatus) {
          case 'active':
            return !inactive && status.toLowerCase() == 'active';
          case 'inactive':
            return inactive || status.toLowerCase() == 'inactive';
          default:
            return true;
        }
      }).toList();
    }
    
    // Apply sorting
    filtered.sort((a, b) {
      int comparison = 0;
      
      switch (sortBy) {
        case 'priority':
          final aPriority = _getPriorityValue(a['priority']) != 3 ? _getPriorityValue(a['priority']) : _getPriorityValue(a['priorityCode']);
          final bPriority = _getPriorityValue(b['priority']) != 3 ? _getPriorityValue(b['priority']) : _getPriorityValue(b['priorityCode']);
          comparison = aPriority.compareTo(bPriority);
          break;
        case 'date':
          final aDate = DateTime.tryParse(a['notificationDate'] ?? a['date'] ?? '') ?? DateTime.now();
          final bDate = DateTime.tryParse(b['notificationDate'] ?? b['date'] ?? '') ?? DateTime.now();
          comparison = aDate.compareTo(bDate);
          break;
        case 'status':
          final aStatus = a['status']?.toString() ?? 'Active';
          final bStatus = b['status']?.toString() ?? 'Active';
          comparison = aStatus.compareTo(bStatus);
          break;
        case 'equipment':
          final aEquipment = a['equipmentNumber']?.toString() ?? '';
          final bEquipment = b['equipmentNumber']?.toString() ?? '';
          comparison = aEquipment.compareTo(bEquipment);
          break;
        default:
          comparison = 0;
      }
      
      return sortAscending ? comparison : -comparison;
    });
    
    filteredNotifications = filtered;
  }
  
  int _getPriorityValue(String? priority) {
    if (priority == null) return 3;
    final priorityLower = priority.toLowerCase();
    if (priorityLower.contains('very high') || priority == '1') return 1;
    if (priorityLower.contains('high') || priority == '2') return 2;
    if (priorityLower.contains('medium') || priority == '3') return 3;
    if (priorityLower.contains('low') || priority == '4' || priority == '5') return 4;
    return 3;
  }

  Color _getPriorityColor(String? priority) {
    if (priority == null) return Colors.grey;
    
    final priorityLower = priority.toLowerCase();
    if (priorityLower.contains('very high') || priorityLower.contains('1')) {
      return Colors.red;
    } else if (priorityLower.contains('high') || priorityLower.contains('2')) {
      return Colors.orange;
    } else if (priorityLower.contains('medium') || priorityLower.contains('3')) {
      return Colors.yellow[700]!;
    } else if (priorityLower.contains('low') || priorityLower.contains('4')) {
      return Colors.green;
    }
    return Colors.grey;
  }

  String _formatDateTime(String? dateTime) {
    if (dateTime == null || dateTime.isEmpty) return 'N/A';
    
    try {
      final dt = DateTime.parse(dateTime);
      return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTime;
    }
  }

  String _formatDuration(String? duration) {
    if (duration == null || duration.isEmpty) return 'N/A';
    
    // Handle SAP duration format like PT12H19M58S
    if (duration.startsWith('PT')) {
      final regex = RegExp(r'PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?');
      final match = regex.firstMatch(duration);
      if (match != null) {
        final hours = match.group(1) ?? '0';
        final minutes = match.group(2) ?? '0';
        final seconds = match.group(3) ?? '0';
        return '${hours}h ${minutes}m ${seconds}s';
      }
    }
    
    return duration;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance Notifications'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNotifications,
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue[700]!, Colors.blue[50]!],
          ),
        ),
        child: Column(
          children: [
            // Header Stats
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Icon(Icons.notifications_active, color: Colors.blue, size: 30),
                            const SizedBox(height: 8),
                            Text(
                              '${filteredNotifications.length}',
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                            Text('${filteredNotifications.length == notifications.length ? 'Total' : 'Filtered'} Notifications'),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Icon(Icons.warning, color: Colors.red, size: 30),
                            const SizedBox(height: 8),
                            Text(
                              '${filteredNotifications.where((n) => n['priority']?.toString().toLowerCase().contains('high') == true || n['priority']?.toString().contains('1') == true || n['priority']?.toString().contains('2') == true).length}',
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red),
                            ),
                            const Text('High Priority'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Filter and Sort Controls
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 5,
                  ),
                ],
              ),
              child: ExpansionTile(
                leading: const Icon(Icons.filter_list, color: Colors.blue),
                title: const Text('Filter & Sort Options'),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Sort Options
                        Row(
                          children: [
                            const Icon(Icons.sort, color: Colors.grey),
                            const SizedBox(width: 8),
                            const Text('Sort by:', style: TextStyle(fontWeight: FontWeight.w500)),
                            const SizedBox(width: 16),
                            Expanded(
                              child: DropdownButton<String>(
                                value: sortBy,
                                isExpanded: true,
                                items: const [
                                  DropdownMenuItem(value: 'date', child: Text('Date')),
                                  DropdownMenuItem(value: 'priority', child: Text('Priority')),
                                  DropdownMenuItem(value: 'status', child: Text('Status')),
                                  DropdownMenuItem(value: 'equipment', child: Text('Equipment')),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    sortBy = value!;
                                    _applyFiltersAndSort();
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            IconButton(
                              icon: Icon(
                                sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
                                color: Colors.blue,
                              ),
                              onPressed: () {
                                setState(() {
                                  sortAscending = !sortAscending;
                                  _applyFiltersAndSort();
                                });
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        
                        // Filter Options
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Priority:', style: TextStyle(fontWeight: FontWeight.w500)),
                                  DropdownButton<String>(
                                    value: filterPriority,
                                    isExpanded: true,
                                    items: const [
                                      DropdownMenuItem(value: 'all', child: Text('All Priorities')),
                                      DropdownMenuItem(value: 'high', child: Text('High Priority')),
                                      DropdownMenuItem(value: 'medium', child: Text('Medium Priority')),
                                      DropdownMenuItem(value: 'low', child: Text('Low Priority')),
                                    ],
                                    onChanged: (value) {
                                      setState(() {
                                        filterPriority = value!;
                                        _applyFiltersAndSort();
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Status:', style: TextStyle(fontWeight: FontWeight.w500)),
                                  DropdownButton<String>(
                                    value: filterStatus,
                                    isExpanded: true,
                                    items: const [
                                      DropdownMenuItem(value: 'all', child: Text('All Status')),
                                      DropdownMenuItem(value: 'active', child: Text('Active Only')),
                                      DropdownMenuItem(value: 'inactive', child: Text('Inactive Only')),
                                    ],
                                    onChanged: (value) {
                                      setState(() {
                                        filterStatus = value!;
                                        _applyFiltersAndSort();
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        
                        // Reset Filters Button
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              setState(() {
                                sortBy = 'date';
                                sortAscending = false;
                                filterPriority = 'all';
                                filterStatus = 'all';
                                _applyFiltersAndSort();
                              });
                            },
                            icon: const Icon(Icons.clear),
                            label: const Text('Reset Filters'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Notifications List
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: isLoading
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Loading notifications...'),
                          ],
                        ),
                      )
                    : error != null
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.error_outline, color: Colors.red, size: 64),
                                const SizedBox(height: 16),
                                Text(
                                  error!,
                                  style: const TextStyle(color: Colors.red),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: _loadNotifications,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          )
                        : filteredNotifications.isEmpty
                            ? const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.notifications_none, color: Colors.grey, size: 64),
                                    SizedBox(height: 16),
                                    Text(
                                      'No notifications found',
                                      style: TextStyle(color: Colors.grey, fontSize: 16),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: filteredNotifications.length,
                                itemBuilder: (context, index) {
                                  final notification = filteredNotifications[index];
                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    elevation: 2,
                                    child: InkWell(
                                      onTap: () => _showNotificationDetails(notification),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            // Header Row
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: _getPriorityColor(notification['priority']),
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                  child: Text(
                                                    notification['priority'] ?? notification['priorityCode'] ?? 'Medium',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    notification['notificationNumber'] ?? notification['id'] ?? 'Unknown',
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                ),
                                                Icon(
                                                  Icons.arrow_forward_ios,
                                                  size: 16,
                                                  color: Colors.grey[400],
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),
                                            
                                            // Description
                                            Text(
                                              notification['description'] ?? notification['title'] ?? 'No description available',
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            
                                            // Details Row - Equipment and Plant
                                            Row(
                                              children: [
                                                Icon(Icons.precision_manufacturing, 
                                                     size: 16, color: Colors.grey[600]),
                                                const SizedBox(width: 4),
                                                Text(
                                                  'Equipment: ${notification['equipmentNumber'] ?? 'Not specified'}',
                                                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                                                ),
                                                const SizedBox(width: 16),
                                                Icon(Icons.factory, size: 16, color: Colors.grey[600]),
                                                const SizedBox(width: 4),
                                                Text(
                                                  'Plant: ${notification['plant'] ?? 'Not specified'}',
                                                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            
                                            // Order Number and Malfunction Time
                                            Row(
                                              children: [
                                                Icon(Icons.assignment, size: 16, color: Colors.grey[600]),
                                                const SizedBox(width: 4),
                                                Text(
                                                  'Order: ${notification['orderNumber'] ?? 'Not assigned'}',
                                                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                                                ),
                                                const SizedBox(width: 16),
                                                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                                                const SizedBox(width: 4),
                                                Text(
                                                  'Malfunction: ${_formatDuration(notification['malfunctionStartTime'])}',
                                                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            
                                            // Notification Date and Time
                                            Row(
                                              children: [
                                                Icon(Icons.calendar_today, 
                                                     size: 16, color: Colors.grey[600]),
                                                const SizedBox(width: 4),
                                                Text(
                                                  _formatDateTime(notification['notificationDate']),
                                                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                                                ),
                                                const SizedBox(width: 16),
                                                Icon(Icons.schedule, size: 16, color: Colors.grey[600]),
                                                const SizedBox(width: 4),
                                                Text(
                                                  'Time: ${_formatDuration(notification['timeOfNotification'])}',
                                                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNotificationDetails(Map<String, dynamic> notification) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.blue[700],
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.white, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Notification Details',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                
                // Content
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Priority and Number
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: _getPriorityColor(notification['priority']),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                notification['priority'] ?? 'N/A',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                notification['notificationNumber'] ?? 'N/A',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        
                        // Description
                        _buildDetailRow('Description', notification['description']),
                        _buildDetailRow('Notification Type', notification['notificationType']),
                        _buildDetailRow('Plant', notification['plant']),
                        _buildDetailRow('Maintenance Plant', notification['maintenancePlant']),
                        _buildDetailRow('Equipment Number', notification['equipmentNumber']),
                        _buildDetailRow('Order Number', notification['orderNumber']),
                        _buildDetailRow('Malfunction Start Time', _formatDuration(notification['malfunctionStartTime'])),
                        _buildDetailRow('Time of Notification', _formatDuration(notification['timeOfNotification'])),
                        _buildDetailRow('Notification Date', _formatDateTime(notification['notificationDate'])),
                        _buildDetailRow('Malfunction Start Date', _formatDateTime(notification['malfunctionStartDate'])),
                        _buildDetailRow('Creation Date', _formatDateTime(notification['creationDate'])),
                        _buildDetailRow('Art Process', notification['artProcess']),
                        _buildDetailRow('Priority Code', notification['priorityCode']),
                        _buildDetailRow('Equipment Data Exists', notification['equipmentDataExists']?.toString()),
                        _buildDetailRow('Status', notification['status'] ?? 'Active'),
                      ],
                    ),
                  ),
                ),
                
                // Actions
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String? value) {
    // Only show the row if the value exists and is not empty
    if (value == null || value.isEmpty || value == 'N/A') {
      return const SizedBox.shrink();
    }
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
