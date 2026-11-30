import 'package:flutter/material.dart';
import 'package:rojgar/services/contact_services.dart';
import 'package:rojgar/widgets/status_badge.dart';
import 'request_details_screen.dart';
import 'package:intl/intl.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  late Future<dynamic> future;

  @override
  void initState() {
    super.initState();
    // 🔴 CHANGED TO getProviderRequests()
    future = ContactService.getProviderRequests(); 
  }

  Future<void> _refresh() async {
    setState(() {
      // 🔴 CHANGED TO getProviderRequests()
      future = ContactService.getProviderRequests();
    });
    await future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Contact Requests', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: FutureBuilder<dynamic>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          List<dynamic> list = [];
          if (snapshot.data is Map && snapshot.data['requests'] is List) {
            list = snapshot.data['requests'];
          } else if (snapshot.data is Map && snapshot.data['data'] is List) {
            list = snapshot.data['data'];
          } else if (snapshot.data is List) {
            list = snapshot.data;
          }

          if (list.isEmpty) {
            return const Center(child: Text('No requests found.'));
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final req = list[index];
                final status = req['status']?.toString() ?? 'pending';
                final name = req['customer_name'] ?? 'Unknown';
                
                String dateStr = '';
                if (req['created_at'] != null) {
                  try {
                    final d = DateTime.parse(req['created_at'].toString());
                    dateStr = DateFormat('MMM dd, yyyy').format(d.toLocal());
                  } catch (_) {}
                }

                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.grey.shade200),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        StatusBadge(status: status),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Text(req['message'] ?? 'No message', maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Text(dateStr, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                      ],
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RequestDetailScreen(requestId: req['id'].toString()),
                        ),
                      );
                      _refresh(); // Refresh list when coming back (in case status changed)
                    },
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