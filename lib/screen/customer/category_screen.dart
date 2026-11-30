import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart'; 
import 'package:rojgar/models/category_model.dart.dart';
import 'package:rojgar/screen/customer/skill_screen.dart';
import 'package:rojgar/services/category_services.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  // --- CORE COLORS ---
  static const Color primaryPurple = Color(0xFF6B46C1);
  static const Color lightPurple = Color(0xFFE8DDF3);
  static const Color bgColor = Color(0xFFF8F9FA);

  // State to hold the selected category
  CategoryModel? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      
      // --- MODERN APP BAR ---
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Categories',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: 0.5,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: Colors.grey.shade200,
            height: 1.0,
          ),
        ),
      ),

      // --- BODY ---
      body: FutureBuilder(
        future: CategoryService.getCategories(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primaryPurple),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                '${snapshot.error}',
                style: const TextStyle(color: Colors.redAccent),
              ),
            );
          }

          // --- LIST EXTRACTION ---
          List<dynamic> list = [];
          if (snapshot.data is Map && snapshot.data['categories'] is List) {
            list = snapshot.data['categories'];
          } else if (snapshot.data is Map && snapshot.data['data'] is List) {
            list = snapshot.data['data'];
          } else if (snapshot.data is List) {
            list = snapshot.data;
          }

          if (list.isEmpty) {
            return const Center(
              child: Text(
                'No categories found',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            );
          }

          // Convert raw list to CategoryModel objects
          final List<CategoryModel> categories = list
              .map((item) => CategoryModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();

          // --- DROPDOWN LAYOUT ---
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select a Service Category',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),

                // 1. THE DROPDOWN MENU
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade300),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<CategoryModel>(
                      isExpanded: true,
                      hint: const Text(
                        'Choose a category...',
                        style: TextStyle(color: Colors.grey),
                      ),
                      value: _selectedCategory,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: primaryPurple),
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                      onChanged: (CategoryModel? newValue) {
                        setState(() {
                          _selectedCategory = newValue;
                        });
                      },
                      items: categories.map<DropdownMenuItem<CategoryModel>>((CategoryModel category) {
                        return DropdownMenuItem<CategoryModel>(
                          value: category,
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: lightPurple,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.category, color: primaryPurple, size: 18),
                              ),
                              const SizedBox(width: 12),
                              Text(category.name),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // 2. DISPLAY SELECTED CATEGORY DETAILS
                if (_selectedCategory != null) ...[
                  const Text(
                    'Selected Category',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: primaryPurple.withOpacity(0.2)),
                      boxShadow: [
                        BoxShadow(
                          color: primaryPurple.withOpacity(0.05),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          height: 80,
                          width: 80,
                          decoration: const BoxDecoration(
                            color: lightPurple,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.handyman,
                            color: primaryPurple,
                            size: 36,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _selectedCategory!.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Explore skilled professionals in this category.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SkillsScreen(
                                    categoryId: _selectedCategory!.id,
                                    title: _selectedCategory!.name,
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryPurple,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'View Available Skills',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  // Empty State when nothing is selected
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 40.0),
                      child: Column(
                        children: [
                          Icon(Icons.touch_app_outlined, size: 60, color: Colors.grey.shade400),
                          const SizedBox(height: 16),
                          Text(
                            'Select a category above to view details.',
                            style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

// ✅ CUSTOM SCROLL BEHAVIOR
// Note: If you are using this in main.dart, you can add 
// scrollBehavior: const AppScrollBehavior() to your MaterialApp.
class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
      };
}