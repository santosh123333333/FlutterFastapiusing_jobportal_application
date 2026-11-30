import 'package:flutter/material.dart';
import 'package:rojgar/services/contact_services.dart';
import 'package:rojgar/widgets/status_badge.dart';

class RequestDetailScreen extends StatefulWidget {
  final String requestId;
  const RequestDetailScreen({super.key, required this.requestId});

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  late Future<dynamic> future;
  bool isUpdating = false;

  @override
  void initState() {
    super.initState();
    future = ContactService.getRequest(widget.requestId);
  }

  Future<void> updateStatus(String status) async {
    if (isUpdating) return;
    setState(() => isUpdating = true);

    try {
      await ContactService.updateStatus(widget.requestId, status);
      if (!mounted) return;

      setState(() {
        future = ContactService.getRequest(widget.requestId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status updated to $status')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Request Details', style: TextStyle(fontWeight: FontWeight.bold)),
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
          if (snapshot.hasError) return Center(child: Text('${snapshot.error}'));
          if (!snapshot.hasData || snapshot.data == null) return const Center(child: Text('Request not found'));

          final raw = snapshot.data is Map && snapshot.data['request'] is Map
              ? snapshot.data['request']
              : snapshot.data;

          if (raw is! Map) return const Center(child: Text('Invalid request data'));

          final request = Map<String, dynamic>.from(raw);
          final status = request['status']?.toString().toLowerCase() ?? 'pending';
          String val(String key) => request[key]?.toString() ?? 'N/A';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(val('customer_name'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
                          StatusBadge(status: status),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(Icons.email_outlined, val('customer_email')),
                      const SizedBox(height: 8),
                      _buildInfoRow(Icons.phone_outlined, val('customer_phone')),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Job Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildDetailRow('Skill ID', val('skill_id')),
                      const Divider(),
                      _buildDetailRow('Message', val('message')),
                      const Divider(),
                      _buildDetailRow('Location', val('location')),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Schedule', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildDetailRow('Preferred Date', val('preferred_date')),
                      const Divider(),
                      _buildDetailRow('Preferred Time', val('preferred_time')),
                      const Divider(),
                      _buildDetailRow('Appointment Date', val('appointment_date')),
                      const Divider(),
                      _buildDetailRow('Appointment Time', val('appointment_time')),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text('Update Request Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              if (isUpdating)
                const Center(child: CircularProgressIndicator())
              else
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _buildStatusButton('pending', Colors.orange, status),
                    _buildStatusButton('accepted', Colors.green, status),
                    _buildStatusButton('rejected', Colors.red, status),
                    _buildStatusButton('completed', Colors.blue, status),
                  ],
                ),
              const SizedBox(height: 30),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Text(text, style: TextStyle(color: Colors.grey.shade800, fontSize: 15)),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 130, child: Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 14, fontWeight: FontWeight.w500))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }

  Widget _buildStatusButton(String buttonStatus, Color color, String currentStatus) {
    final isCurrent = buttonStatus == currentStatus;
    return ElevatedButton(
      onPressed: isCurrent ? null : () => updateStatus(buttonStatus),
      style: ElevatedButton.styleFrom(
        backgroundColor: isCurrent ? color : Colors.white,
        foregroundColor: isCurrent ? Colors.white : color,
        elevation: 0,
        side: BorderSide(color: color),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(buttonStatus.capitalize(), style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}