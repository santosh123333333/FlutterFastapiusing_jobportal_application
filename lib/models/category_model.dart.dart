class CategoryModel {
  final int id;
  final String name;
  final String? description;
  final String? image;

  CategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.image,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: (json['id'] as num).toInt(),
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      image: (json['image'] ?? json['image_url'])?.toString(),
    );
  }
}