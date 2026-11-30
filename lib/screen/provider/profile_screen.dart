
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/provider_service.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<dynamic> future;

  bool isUploading = false;
  bool isDeleting = false;

  @override
  void initState() {
    super.initState();
    future = ProviderService.getMyProfile();
  }

  // ==========================================
  // RELOAD PROFILE
  // ==========================================

  Future<void> reload() async {
    if (!mounted) return;

    final newFuture = ProviderService.getMyProfile();

    setState(() {
      future = newFuture;
    });

    try {
      await newFuture;
    } catch (e) {
      debugPrint('Profile reload error: $e');
    }
  }

  // ==========================================
  // SHOW MESSAGE
  // ==========================================

  void showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==========================================
  // DEFAULT PROFILE IMAGE
  // ==========================================

  Widget defaultProfileImage() {
    return Container(
      width: 120,
      height: 120,
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: const Icon(
        Icons.person,
        size: 65,
        color: Colors.grey,
      ),
    );
  }

  // ==========================================
  // UPLOAD PROFILE IMAGE
  // ==========================================

  Future<void> uploadImage() async {
    if (isUploading || isDeleting) return;

    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1000,
        maxHeight: 1000,
      );

      if (image == null || !mounted) return;

      setState(() {
        isUploading = true;
      });

      await ProviderService.uploadProfileImage(image);

      if (!mounted) return;

      showMessage('Profile image uploaded successfully!');

      await reload();
    } catch (e) {
      debugPrint('Profile upload error: $e');

      showMessage(
        'Failed to upload profile image: $e',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          isUploading = false;
        });
      }
    }
  }

  // ==========================================
  // DELETE PROFILE IMAGE
  // ==========================================

  Future<void> deleteImage() async {
    if (isDeleting || isUploading) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Remove Profile Image'),
          content: const Text(
            'Are you sure you want to remove your profile image?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      setState(() {
        isDeleting = true;
      });

      await ProviderService.deleteProfileImage();

      if (!mounted) return;

      showMessage('Profile image removed successfully!');

      await reload();
    } catch (e) {
      debugPrint('Profile image deletion error: $e');

      showMessage(
        'Failed to remove profile image: $e',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          isDeleting = false;
        });
      }
    }
  }

  // ==========================================
  // PROFILE IMAGE WIDGET
  // ==========================================

  Widget buildProfileImage(String? imageUrl) {
    final url = imageUrl?.trim() ?? '';

    final validImage = url.startsWith('https://') &&
        !url.contains('example.com') &&
        Uri.tryParse(url)?.host.isNotEmpty == true;

    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.shade200,
        border: Border.all(
          color: Theme.of(context).colorScheme.primary,
          width: 3,
        ),
      ),
      child: ClipOval(
        child: !validImage
            ? defaultProfileImage()
            : Image.network(
                url,
                width: 120,
                height: 120,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  debugPrint('Profile image error: $error');

                  return defaultProfileImage();
                },
                loadingBuilder: (
                  context,
                  child,
                  loadingProgress,
                ) {
                  if (loadingProgress == null) {
                    return child;
                  }

                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                },
              ),
      ),
    );
  }

  // ==========================================
  // PROFILE INFORMATION TILE
  // ==========================================

  Widget buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          value.isEmpty ? 'Not provided' : value,
        ),
      ),
    );
  }

  // ==========================================
  // EDIT PROFILE
  // ==========================================

  Future<void> editProfile(
    Map<String, dynamic> profile,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          profile: profile,
        ),
      ),
    );

    if (mounted) {
      await reload();
    }
  }

  // ==========================================
  // BUILD PROFILE SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Upload profile image',
            onPressed: isUploading || isDeleting
                ? null
                : uploadImage,
            icon: const Icon(Icons.add_a_photo),
          ),
          IconButton(
            tooltip: 'Refresh profile',
            onPressed: isUploading || isDeleting
                ? null
                : () => reload(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: FutureBuilder<dynamic>(
        future: future,
        builder: (context, snapshot) {
          // ==================================
          // LOADING
          // ==================================

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // ==================================
          // ERROR
          // ==================================

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 60,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Unable to load profile',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => reload(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          // ==================================
          // EMPTY RESPONSE
          // ==================================

          if (!snapshot.hasData ||
              snapshot.data == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.person_off,
                    size: 60,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'No profile information found',
                  ),
                  const SizedBox(height: 15),
                  FilledButton(
                    onPressed: () => reload(),
                    child: const Text('Refresh'),
                  ),
                ],
              ),
            );
          }

          // ==================================
          // EXTRACT PROFILE DATA
          // ==================================

          final response = snapshot.data;

          final raw = response is Map &&
                  response['provider'] is Map
              ? response['provider']
              : response;

          if (raw is! Map) {
            return const Center(
              child: Text('Invalid profile response'),
            );
          }

          final p = Map<String, dynamic>.from(raw);

          final String name =
              p['full_name']?.toString() ?? '';

          final String email =
              p['email']?.toString() ?? '';

          final String phone =
              p['phone']?.toString() ?? '';

          final String city =
              p['city']?.toString() ?? '';

          final String address =
              p['address']?.toString() ?? '';

          final String bio =
              p['bio']?.toString() ?? '';

          final String? image =
              p['profile_image']?.toString();

          debugPrint('PROFILE IMAGE URL: $image');

          // ==================================
          // PROFILE UI
          // ==================================

          return RefreshIndicator(
            onRefresh: reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                // PROFILE HEADER

                Center(
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          buildProfileImage(image),

                          CircleAvatar(
                            radius: 20,
                            backgroundColor:
                                Theme.of(context)
                                    .colorScheme
                                    .primary,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              tooltip: 'Change photo',
                              onPressed:
                                  isUploading || isDeleting
                                      ? null
                                      : uploadImage,
                              icon: const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      Text(
                        name.isEmpty ? 'My Profile' : name,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        email,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                        ),
                      ),

                      const SizedBox(height: 10),

                      if (isUploading || isDeleting)
                        const Column(
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 8),
                            Text('Please wait...'),
                          ],
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // PERSONAL INFORMATION

                const Text(
                  'Personal Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                buildInfoTile(
                  icon: Icons.person,
                  title: 'Full Name',
                  value: name,
                ),

                buildInfoTile(
                  icon: Icons.email,
                  title: 'Email',
                  value: email,
                ),

                buildInfoTile(
                  icon: Icons.phone,
                  title: 'Phone',
                  value: phone,
                ),

                buildInfoTile(
                  icon: Icons.location_city,
                  title: 'City',
                  value: city,
                ),

                buildInfoTile(
                  icon: Icons.home,
                  title: 'Address',
                  value: address,
                ),

                buildInfoTile(
                  icon: Icons.description,
                  title: 'Bio',
                  value: bio,
                ),

                const SizedBox(height: 20),

                // EDIT PROFILE BUTTON

                SizedBox(
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: () => editProfile(p),
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit Profile'),
                  ),
                ),

                const SizedBox(height: 12),

                // REMOVE IMAGE BUTTON

                SizedBox(
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed:
                        isUploading ||
                                isDeleting ||
                                image == null ||
                                image.trim().isEmpty
                            ? null
                            : deleteImage,
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    label: const Text(
                      'Remove Profile Image',
                      style: TextStyle(
                        color: Colors.red,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),
              ],
            ),
          );
        },
      ),
    );
  }
}
