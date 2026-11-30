import 'package:flutter/material.dart';
import 'package:rojgar/models/sill_model.dart';
import 'package:rojgar/screen/provider/add_skills_screen.dart';
import 'package:rojgar/services/skill_services.dart';


import 'edit_skill_screen.dart';

class MySkillsScreen extends StatefulWidget {
  const MySkillsScreen({super.key});

  @override
  State<MySkillsScreen> createState() => _MySkillsScreenState();
}

class _MySkillsScreenState extends State<MySkillsScreen> {
  late Future<dynamic> future;

  @override
  void initState() {
    super.initState();
    future = SkillService.getMySkills();
  }

  List<dynamic> extract(dynamic data) {
    if (data is List) return data;

    if (data is Map) {
      for (final key in ['items', 'results', 'data', 'skills']) {
        if (data[key] is List) return data[key];
      }
    }

    return [];
  }

  void reload() {
    setState(() {
      future = SkillService.getMySkills();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Skills')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddSkillScreen(),
            ),
          );

          if (mounted) reload();
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Skill'),
      ),
      body: FutureBuilder(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }

          final list = extract(snapshot.data);

          if (list.isEmpty) {
            return const Center(
              child: Text('You have not added any skills.'),
            );
          }

          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, index) {
              final skill = SkillModel.fromJson(
                Map<String, dynamic>.from(list[index]),
              );

              return Card(
                child: ListTile(
                  title: Text(skill.name),
                  subtitle: Text(skill.location),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'edit') {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                EditSkillScreen(skill: skill),
                          ),
                        );

                        if (mounted) reload();
                      } else if (value == 'delete') {
                        try {
                          await SkillService.deleteSkill(skill.id);
                          reload();
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              SnackBar(content: Text('$e')),
                            );
                          }
                        }
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}