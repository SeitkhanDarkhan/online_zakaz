// Категория моделі
class CategoryModel {
  final String id;  // Бірегей идентификатор
  final String name;  // Категория аты

  CategoryModel({
    required this.id,
    required this.name,
  });

  // JSON-нан CategoryModel құру
  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? '',  // Егер жоқ болса, бос жол
      name: json['name'] ?? '',
    );
  }

  // CategoryModel-ді JSON-ға түрлендіру
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}