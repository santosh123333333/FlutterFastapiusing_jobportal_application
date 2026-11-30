
class ProviderModel {
  final int id;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String? profileImage;
  final String? bio;
  final bool isActive;

  ProviderModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    this.profileImage,
    this.bio,
    this.isActive = true,
  });

  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    return ProviderModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      fullName: json['full_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      profileImage: json['profile_image']?.toString(),
      bio: json['bio']?.toString(),
      isActive: json['is_active'] == true ||
          json['is_active']?.toString().toLowerCase() == 'true' ||
          json['is_active'] == 1 ||
          json['is_active']?.toString() == '1',
    );
  }
}
