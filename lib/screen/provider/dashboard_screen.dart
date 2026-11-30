import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart'; // Required for mouse dragging
import 'package:provider/provider.dart';
import 'package:rojgar/services/contact_services.dart';
import 'package:rojgar/providers/auth_provider.dart';

// 🔴 IMPORT LOGIN SCREEN FOR LOGOUT
import 'login_screen.dart'; 

import 'request_screen.dart';
import 'profile_screen.dart';
import 'my_skills_screen.dart';
import 'change_password_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  // --- CORE COLORS (Matched to the premium purple theme) ---
  static const Color primaryPurple = Color(0xFF6B46C1);
  static const Color darkPurple = Color(0xFF4A00E0);
  static const Color lightPurple = Color(0xFFF3E8FF);
  static const Color bgColor = Color(0xFFF8F9FA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      
      // --- 1. MODERN GRADIENT APP BAR ---
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(120.0),
        child: AppBar(
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [darkPurple, Color(0xFF8E2DE2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
          ),
          elevation: 0,
          leading: const SizedBox(), // Removes default back button space
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Provider Dashboard',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Manage your profile and requests',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16.0, top: 8.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.logout_rounded, color: Colors.white, size: 22),
                  tooltip: 'Logout',
                  onPressed: () async {
                    try {
                      await context.read<AuthProvider>().logout();
                    } catch (e) {
                      debugPrint("Logout API error: $e");
                    } finally {
                      if (context.mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()), 
                          (route) => false,
                        );
                      }
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      
      // --- 2. BODY CONTENT ---
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 12),
          
          // LIST ITEMS
          _item(context, Icons.person_outline_rounded, 'My Profile', 'Manage your personal details', const ProfileScreen()),
          _item(context, Icons.handyman_outlined, 'My Skills', 'Update your professional skills', const MySkillsScreen()),
          _item(context, Icons.inbox_outlined, 'Contact Requests', 'View and manage client messages', const RequestsScreen()),
          _item(context, Icons.lock_outline_rounded, 'Change Password', 'Keep your account secure', const ChangePasswordScreen()),
          
          const SizedBox(height: 80), // Padding for bottom nav
        ],
      ),
      
      // --- 3. CUSTOM BOTTOM NAVIGATION BAR ---
      bottomNavigationBar: const CustomBottomNavBar(),
    );
  }

  // --- UPDATED LIST ITEM WIDGET ---
  Widget _item(BuildContext context, IconData icon, String title, String subtitle, Widget screen) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => screen),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Icon Container
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: lightPurple,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: primaryPurple, size: 24),
              ),
              const SizedBox(width: 16),
              // Text Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Arrow
              const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.black26),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Custom Bottom Navigation Bar (FIXED FOR OVERFLOW) ---
class CustomBottomNavBar extends StatefulWidget {
  const CustomBottomNavBar({super.key});

  @override
  State<CustomBottomNavBar> createState() => _CustomBottomNavBarState();
}

class _CustomBottomNavBarState extends State<CustomBottomNavBar> {
  
  Future<int> fetchContactRequestCount() async {
    try {
      final dynamic response = await ContactService.getProviderRequests();
      List<dynamic> requests = [];

      if (response is Map) {
        if (response['data'] is List) requests = response['data'];
        else if (response['requests'] is List) requests = response['requests'];
      } else if (response is List) {
        requests = response;
      }

      return requests.where((req) {
        final status = req['status']?.toString().toLowerCase() ?? '';
        return status == 'pending';
      }).length;

    } catch (e) {
      debugPrint("Error fetching count: $e");
      return 0; 
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: 76,
        margin: const EdgeInsets.only(left: 20, right: 20, bottom: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF141418),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // 1. Home Icon
            Expanded(
              child: _navIcon(context, Icons.home_outlined, () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const MySkillsScreen()));
              }),
            ),
            
            // 2. Grid Icon
            Expanded(
              child: _navIcon(context, Icons.grid_view_rounded, () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Grid Clicked')));
              }),
            ),
            
            // 3. Badged Icon (Bar Chart)
            Expanded(
              child: FutureBuilder<int>(
                future: fetchContactRequestCount(),
                builder: (context, snapshot) {
                  int accurateCount = snapshot.hasData ? snapshot.data! : 0;
                  return _badgedNavIcon(
                    context,
                    Icons.bar_chart_outlined,
                    accurateCount,
                    () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RequestsScreen()),
                      );
                      if (mounted) setState(() {}); 
                    },
                  );
                },
              ),
            ),
            
            // 4. Floating Profile Button
            Expanded(
              child: Center(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                    },
                    customBorder: const CircleBorder(),
                    child: Container(
                      height: 48, 
                      width: 48,  
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.2),
                            blurRadius: 10,
                            spreadRadius: 2,
                          )
                        ]
                      ),
                      child: const Icon(Icons.person_rounded, color: Colors.black, size: 24),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navIcon(BuildContext context, IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Icon(icon, color: Colors.white60, size: 26),
          ),
        ),
      ),
    );
  }

  Widget _badgedNavIcon(BuildContext context, IconData icon, int count, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Stack(
              clipBehavior: Clip.none, 
              children: [
                const Icon(
                  Icons.bar_chart_outlined,
                  color: Colors.white60,
                  size: 26,
                ),
                if (count > 0)
                  Positioned(
                    right: -6,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2), 
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Center(
                        child: Text(
                          count > 99 ? '99+' : count.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            height: 1.0,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ✅ CUSTOM SCROLL BEHAVIOR: Allows moving/scrolling with a Mouse on Web/Windows
class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
      };
}