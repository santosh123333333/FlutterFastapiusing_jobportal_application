import 'package:flutter/material.dart';
import 'package:rojgar/models/sill_model.dart';
import 'package:rojgar/screen/customer/provider_details_screen.dart';

import 'contact_provider_screen.dart';

class SkillDetailScreen extends StatelessWidget {
  final SkillModel skill;

  const SkillDetailScreen({
    super.key,
    required this.skill,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Skill Details')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          if (skill.imageUrl != null &&
              skill.imageUrl!.isNotEmpty)
            Image.network(
              skill.imageUrl!,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.image_not_supported),
            ),
          const SizedBox(height: 16),
          Text(
            skill.name,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Text(
            '${skill.hourlyRate} per hour',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(height: 30),
          Text(skill.description),
          const SizedBox(height: 15),
          Text('Location: ${skill.location}'),
          Text('Experience: ${skill.experienceYears} years'),
          Text('Phone: ${skill.phone}'),
          Text('WhatsApp: ${skill.whatsapp}'),
          Text('Email: ${skill.email}'),
          const SizedBox(height: 25),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProviderDetailScreen(
                    providerId: skill.providerId,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.person),
            label: const Text('View Provider'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ContactProviderScreen(
                    skill: skill,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.message),
            label: const Text('Contact Provider'),
          ),
        ],
      ),
    );
  }
}