
import 'package:flutter/material.dart';

import '../../models/provider_model.dart';
import '../../services/provider_service.dart';

class ProviderDetailScreen extends StatelessWidget {
  final String providerId;

  const ProviderDetailScreen({
    super.key,
    required this.providerId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Provider Details'),
      ),
      body: FutureBuilder<dynamic>(
        future: ProviderService.getProvider(providerId),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Error: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text('Provider not found'),
            );
          }

          try {
            final response = snapshot.data;

            final raw = response is Map &&
                    response['provider'] is Map
                ? response['provider']
                : response;

            if (raw is! Map) {
              return const Center(
                child: Text('Invalid provider data'),
              );
            }

            final provider = ProviderModel.fromJson(
              Map<String, dynamic>.from(raw),
            );

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage:
                        provider.profileImage != null &&
                                provider.profileImage!.isNotEmpty
                            ? NetworkImage(provider.profileImage!)
                            : null,
                    child: provider.profileImage == null ||
                            provider.profileImage!.isEmpty
                        ? const Icon(Icons.person, size: 50)
                        : null,
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    provider.fullName,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall,
                  ),
                ),
                Center(
                  child: Text(
                    '${provider.city}, ${provider.address}',
                  ),
                ),
                const Divider(height: 30),
                Text(
                  provider.bio ?? 'No biography available',
                ),
                ListTile(
                  leading: const Icon(Icons.phone),
                  title: Text(provider.phone),
                ),
                ListTile(
                  leading: const Icon(Icons.email),
                  title: Text(provider.email),
                ),
              ],
            );
          } catch (e) {
            return Center(
              child: Text('Provider data error: $e'),
            );
          }
        },
      ),
    );
  }
}
