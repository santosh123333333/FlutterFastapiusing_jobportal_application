
class ContactRequestModel {
  final String id;
  final int skillId;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String message;
  final String status;
  final DateTime? createdAt;

  ContactRequestModel({
    required this.id,
    required this.skillId,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.message,
    required this.status,
    this.createdAt,
  });

  factory ContactRequestModel.fromJson(Map<String, dynamic> json) {
    return ContactRequestModel(
      id: json['id']?.toString() ?? '',
      skillId: int.tryParse(json['skill_id']?.toString() ?? '') ?? 0,
      customerName: json['customer_name']?.toString() ?? '',
      customerEmail: json['customer_email']?.toString() ?? '',
      customerPhone: json['customer_phone']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'].toString()),
    );
  }
}
