import 'package:flutter/material.dart';
import 'package:rojgar/models/sill_model.dart';
import 'package:rojgar/services/skill_services.dart';

import '../../widgets/skill_card.dart';
import 'skill_detail_screen.dart';

class SkillsScreen extends StatefulWidget {
  final int? categoryId;
  final String? title;

  const SkillsScreen({
    super.key,
    this.categoryId,
    this.title,
  });

  @override
  State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen> {
  final searchController = TextEditingController();
  final cityController = TextEditingController();

  late Future<dynamic> future;

  @override
  void initState() {
    super.initState();
    future = SkillService.getSkills(
      categoryId: widget.categoryId,
    );
  }

  void search() {
    setState(() {
      future = SkillService.getSkills(
        search: searchController.text,
        categoryId: widget.categoryId,
        city: cityController.text,
      );
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? 'Find Skills'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: searchController,
                  onSubmitted: (_) => search(),
                  decoration: InputDecoration(
                    hintText: 'Search skill',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      onPressed: search,
                      icon: const Icon(Icons.arrow_forward),
                    ),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: cityController,
                  onSubmitted: (_) => search(),
                  decoration: const InputDecoration(
                    hintText: 'Filter by city',
                    prefixIcon: Icon(Icons.location_city),
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('${snapshot.error}'),
                  );
                }

                // --- FIXED LIST EXTRACTION ---
                List<dynamic> list = [];
                if (snapshot.data is Map && snapshot.data['skills'] is List) {
                  list = snapshot.data['skills']; // From your API
                } else if (snapshot.data is Map && snapshot.data['data'] is List) {
                  list = snapshot.data['data']; // Fallback
                } else if (snapshot.data is List) {
                  list = snapshot.data; // Fallback
                }

                if (list.isEmpty) {
                  return const Center(
                    child: Text('No skills found'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final skill = SkillModel.fromJson(
                      Map<String, dynamic>.from(list[index]),
                    );

                    return SkillCard(
                      skill: skill,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SkillDetailScreen(
                              skill: skill,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}