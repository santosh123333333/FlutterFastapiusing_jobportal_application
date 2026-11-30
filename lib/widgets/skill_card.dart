import 'package:flutter/material.dart';
import 'package:rojgar/models/sill_model.dart';


class SkillCard extends StatelessWidget {
  final SkillModel skill;
  final VoidCallback onTap;

  const SkillCard({
    super.key,
    required this.skill,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: skill.imageUrl == null || skill.imageUrl!.isEmpty
            ? const CircleAvatar(child: Icon(Icons.handyman))
            : CircleAvatar(
                backgroundImage: NetworkImage(skill.imageUrl!),
              ),
        title: Text(skill.name),
        subtitle: Text(
          '${skill.location} • ${skill.experienceYears} years experience',
        ),
        trailing: Text(
          '${skill.hourlyRate.toStringAsFixed(0)}/hr',
        ),
        onTap: onTap,
      ),
    );
  }
}