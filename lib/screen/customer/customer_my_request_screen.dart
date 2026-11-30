import 'package:flutter/material.dart';
import 'package:rojgar/services/contact_services.dart';
import 'package:rojgar/widgets/status_badge.dart'; 
import 'package:intl/intl.dart'; 

class CustomerMyRequestsScreen extends StatefulWidget {
  const CustomerMyRequestsScreen({super.key});

  @override
  State<CustomerMyRequestsScreen> createState() => _CustomerMyRequestsScreenState();
}

class _CustomerMyRequestsScreenState extends State<CustomerMyRequestsScreen> {
  late Future<dynamic> future;

  @override
  void initState() {
    super.initState();
    future = ContactService.getMyRequests(); 
  }

  Future<void> _refreshData() async {
    setState(() {
      future = ContactService.getMyRequests();
    });
    await future; 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('My Requests', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: FutureBuilder(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          // Safely extract list from API response
          List<dynamic> requests = [];
          if (snapshot.data is Map && snapshot.data['data'] is List) {
            requests = snapshot.data['data'];
          } else if (snapshot.data is Map && snapshot.data['requests'] is List) {
            requests = snapshot.data['requests'];
          } else if (snapshot.data is List) {
            requests = snapshot.data;
          }

          if (requests.isEmpty) {
            return const Center(child: Text('You have not made any requests yet.'));
          }

          return RefreshIndicator(
            onRefresh: _refreshData,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(), 
              padding: const EdgeInsets.all(16),
              itemCount: requests.length,
              itemBuilder: (context, index) {
                final req = requests[index];
                
                // Get Status
                final status = req['status']?.toString() ?? 'pending';
                
                // 🔴 GET NAMES: Customer Name & Provider Name
                final customerName = req['customer_name'] ?? 'Unknown Customer';
                final providerName = req['provider_name'] ?? req['skill_name'] ?? 'Service Provider';
                
                // Safely format date
                String formattedDate = 'N/A';
                if (req['created_at'] != null) {
                  try {
                    final date = DateTime.parse(req['created_at'].toString());
                    formattedDate = DateFormat('MMM dd, yyyy').format(date.toLocal());
                  } catch (e) {
                    debugPrint("Date parse error: $e");
                  }
                }

                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.grey.shade200),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- Top Row: Name and Status Badge ---
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Shows Customer Name
                                  Text(
                                    customerName,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  // Shows Provider/Service Name
                                  Text(
                                    'To: $providerName',
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            // Status Badge (Green for accepted, etc.)
                            StatusBadge(status: status), 
                          ],
                        ),
                        
                        const Divider(height: 24),
                        
                        // --- Message ---
                        Text(
                          req['message'] ?? 'No message provided',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey.shade800),
                        ),
                        
                        const SizedBox(height: 12),
                        
                        // --- Date ---
                        Row(
                          children: [
                            Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade500),
                            const SizedBox(width: 4),
                            Text(
                              formattedDate,
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}