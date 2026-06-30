// Тағам моделі
class FoodModel {
  final String id;  // Бірегей идентификатор
  final String name;  // Тағам аты
  final double price;  // Бағасы
  final String imageUrl;  // Сурет мекенжайы
  final String remark;  // Сипаттамасы
  final double score;  // Рейтингі
  final String typeId;  // Категория идентификаторы
  final int? quantity;  // Саны (опционалды, корзинада қолданылады)

  FoodModel({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.remark,
    required this.score,
    required this.typeId,
    this.quantity,  // Бұл өріс опционалды
  });

  // JSON-нан FoodModel құру
  factory FoodModel.fromJson(Map<String, dynamic> json) {
    return FoodModel(
      id: json['id'] ?? '',  // Егер жоқ болса, бос жол
      name: json['name'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,  // double-ға түрлендіру
      imageUrl: json['image_url'] ?? '',
      remark: json['remark'] ?? '',
      score: double.tryParse(json['score'].toString()) ?? 0.0,
      typeId: json['type_id'] ?? '',
      quantity: json['quantity'],  // Бұл null болуы мүмкін
    );
  }

  // FoodModel-ді JSON-ға түрлендіру
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'image_url': imageUrl,
      'remark': remark,
      'score': score,
      'type_id': typeId,
      'quantity': quantity,
    };
  }
}