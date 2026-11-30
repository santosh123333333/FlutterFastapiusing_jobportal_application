import 'package:flutter/material.dart';
import 'package:rojgar/models/category_model.dart.dart';
import 'package:rojgar/services/category_services.dart';
import 'package:rojgar/services/skill_services.dart';


class AddSkillScreen extends StatefulWidget {
  const AddSkillScreen({super.key});

  @override
  State<AddSkillScreen> createState() => _AddSkillScreenState();
}

class _AddSkillScreenState extends State<AddSkillScreen> {
  final formKey = GlobalKey<FormState>();

  final name = TextEditingController();
  final description = TextEditingController();
  final years = TextEditingController();
  final rate = TextEditingController();
  final location = TextEditingController();
  final phone = TextEditingController();
  final whatsapp = TextEditingController();
  final email = TextEditingController();
  final imageUrl = TextEditingController();

  int? categoryId;
  bool loading = false;

  @override
  void dispose() {
    name.dispose();
    description.dispose();
    years.dispose();
    rate.dispose();
    location.dispose();
    phone.dispose();
    whatsapp.dispose();
    email.dispose();
    imageUrl.dispose();
    super.dispose();
  }

  List<dynamic> extract(dynamic data) {
    if (data is List) return data;

    if (data is Map) {
      for (final key in ['items', 'results', 'data', 'categories']) {
        if (data[key] is List) return data[key];
      }
    }

    return [];
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;

    if (categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      await SkillService.createSkill({
        'category_id': categoryId,
        'name': name.text.trim(),
        'description': description.text.trim(),
        'experience_years': int.parse(years.text),
        'hourly_rate': double.parse(rate.text),
        'location': location.text.trim(),
        'phone': phone.text.trim(),
        'whatsapp': whatsapp.text.trim(),
        'email': email.text.trim(),
        'image_url': imageUrl.text.trim().isEmpty
            ? null
            : imageUrl.text.trim(),
      });

      if (mounted) Navigator.pop(context);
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
      appBar: AppBar(title: const Text('Add Skill')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            FutureBuilder(
              future: CategoryService.getCategories(),
              builder: (context, snapshot) {
                final rows = extract(snapshot.data);

                final categories = rows.map((e) {
                  return CategoryModel.fromJson(
                    Map<String, dynamic>.from(e),
                  );
                }).toList();

                return DropdownButtonFormField<int>(
                  value: categoryId,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: categories.map((c) {
                    return DropdownMenuItem(
                      value: c.id,
                      child: Text(c.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => categoryId = value);
                  },
                );
              },
            ),
            const SizedBox(height: 12),
            _field(name, 'Skill Name'),
            _field(description, 'Description', lines: 3),
            _field(years, 'Experience Years',
                type: TextInputType.number),
            _field(rate, 'Hourly Rate',
                type: const TextInputType.numberWithOptions(
                    decimal: true)),
            _field(location, 'Location'),
            _field(phone, 'Phone'),
            _field(whatsapp, 'WhatsApp'),
            _field(email, 'Email'),
            _field(imageUrl, 'Image URL (optional)', required: false),
            FilledButton(
              onPressed: loading ? null : save,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text('Save Skill'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? type,
    int lines = 1,
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        maxLines: lines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (required &&
              (value == null || value.trim().isEmpty)) {
            return 'Required';
          }

          if (controller == years &&
              value != null &&
              int.tryParse(value) == null) {
            return 'Enter a valid number';
          }

          if (controller == rate &&
              value != null &&
              double.tryParse(value) == null) {
            return 'Enter a valid rate';
          }

          return null;
        },
      ),
    );
  }
}