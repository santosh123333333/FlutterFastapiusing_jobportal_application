import 'package:flutter/material.dart';
import 'package:rojgar/models/sill_model.dart';
import 'package:rojgar/services/skill_services.dart';




class EditSkillScreen extends StatefulWidget {
  final SkillModel skill;

  const EditSkillScreen({
    super.key,
    required this.skill,
  });

  @override
  State<EditSkillScreen> createState() => _EditSkillScreenState();
}

class _EditSkillScreenState extends State<EditSkillScreen> {
  final formKey = GlobalKey<FormState>();

  late final name =
      TextEditingController(text: widget.skill.name);
  late final description =
      TextEditingController(text: widget.skill.description);
  late final years =
      TextEditingController(text: '${widget.skill.experienceYears}');
  late final rate =
      TextEditingController(text: '${widget.skill.hourlyRate}');
  late final location =
      TextEditingController(text: widget.skill.location);
  late final phone =
      TextEditingController(text: widget.skill.phone);
  late final whatsapp =
      TextEditingController(text: widget.skill.whatsapp);
  late final email =
      TextEditingController(text: widget.skill.email);
  late final imageUrl =
      TextEditingController(text: widget.skill.imageUrl ?? '');

  bool active = true;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    active = widget.skill.isActive;
  }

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

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      await SkillService.updateSkill(widget.skill.id, {
        'category_id': widget.skill.categoryId,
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
        'is_active': active,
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
      appBar: AppBar(title: const Text('Edit Skill')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(name, 'Skill Name'),
            _field(description, 'Description'),
            _field(years, 'Experience Years'),
            _field(rate, 'Hourly Rate'),
            _field(location, 'Location'),
            _field(phone, 'Phone'),
            _field(whatsapp, 'WhatsApp'),
            _field(email, 'Email'),
            _field(imageUrl, 'Image URL', required: false),
            SwitchListTile(
              title: const Text('Active'),
              value: active,
              onChanged: (value) {
                setState(() => active = value);
              },
            ),
            FilledButton(
              onPressed: loading ? null : save,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text('Update Skill'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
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