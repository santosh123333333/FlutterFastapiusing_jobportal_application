
class SkillModel {
  final int id;
  final String providerId; // UUID
  final int categoryId;
  final String name;
  final String description;
  final int experienceYears;
  final double hourlyRate;
  final String location;
  final String phone;
  final String whatsapp;
  final String email;
  final String? imageUrl;
  final bool isActive;

  SkillModel({
    required this.id,
    required this.providerId,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.experienceYears,
    required this.hourlyRate,
    required this.location,
    required this.phone,
    required this.whatsapp,
    required this.email,
    this.imageUrl,
    this.isActive = true,
  });

  factory SkillModel.fromJson(Map<String, dynamic> json) {
    int toInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    double toDouble(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0;
    }

    return SkillModel(
      id: toInt(json['id']),
      providerId: json['provider_id']?.toString() ?? '',
      categoryId: toInt(json['category_id']),
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      experienceYears: toInt(json['experience_years']),
      hourlyRate: toDouble(json['hourly_rate']),
      location: json['location']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      whatsapp: json['whatsapp']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      imageUrl: json['image_url']?.toString(),
      isActive: json['is_active'] is bool
          ? json['is_active'] as bool
          : true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'name': name,
      'description': description,
      'experience_years': experienceYears,
      'hourly_rate': hourlyRate,
      'location': location,
      'phone': phone,
      'whatsapp': whatsapp,
      'email': email,
      'image_url': imageUrl,
      'is_active': isActive,
    };
  }
}
