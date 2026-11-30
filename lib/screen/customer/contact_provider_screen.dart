import 'package:flutter/material.dart';
import 'package:rojgar/models/sill_model.dart';
import 'package:rojgar/services/contact_services.dart';



class ContactProviderScreen extends StatefulWidget {
  final SkillModel skill;

  const ContactProviderScreen({
    super.key,
    required this.skill,
  });

  @override
  State<ContactProviderScreen> createState() =>
      _ContactProviderScreenState();
}

class _ContactProviderScreenState
    extends State<ContactProviderScreen> {
  final formKey = GlobalKey<FormState>();

  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final message = TextEditingController();

  bool loading = false;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    phone.dispose();
    message.dispose();
    super.dispose();
  }

  Future<void> submitRequest() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      await ContactService.createRequest({
        'skill_id': widget.skill.id,
        'customer_name': name.text.trim(),
        'customer_email': email.text.trim(),
        'customer_phone': phone.text.trim(),
        'message': message.text.trim(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Contact request sent successfully'),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact Provider')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text(
              'Contact ${widget.skill.name}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            _field(name, 'Your Name'),
            _field(email, 'Email Address'),
            _field(phone, 'Phone Number'),
            _field(message, 'Message', lines: 4),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: loading ? null : submitRequest,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text('Send Request'),
            ),
            const SizedBox(height: 12),
            const Text(
              'No customer account or login is required.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    int lines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: lines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'This field is required';
          }
          return null;
        },
      ),
    );
  }
}