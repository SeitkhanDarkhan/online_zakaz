import 'package:module_a2_tablet_function/models/food_model.dart';  // Тағам моделі

// Корзинадағы элементтің моделі
class CartItemModel {
  final String name;  // Тағам аты
  final double price;  // Бағасы
  final String imageUrl;  // Сурет мекенжайы
  final double score;  // Рейтингі
  int quantity;  // Саны (өзгеруі мүмкін)

  CartItemModel({
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.score,
    this.quantity = 1,  // Бастапқы сан 1
  });

  // FoodModel-ден CartItemModel құру
  factory CartItemModel.fromFoodModel(FoodModel food, {int quantity = 1}) {
    return CartItemModel(
      name: food.name,
      price: food.price,
      imageUrl: food.imageUrl,
      score: food.score,
      quantity: quantity,
    );
  }

  // JSON-нан CartItemModel құру
  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      name: json['name'] ?? '',  // Егер жоқ болса, бос жол
      price: double.tryParse(json['price'].toString()) ?? 0.0,  // double-ға түрлендіру
      imageUrl: json['image_url'] ?? '',
      score: double.tryParse(json['score'].toString()) ?? 0.0,
      quantity: json['quantity'] ?? 1,
    );
  }

  // CartItemModel-ді JSON-ға түрлендіру
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
      'image_url': imageUrl,
      'score': score,
      'quantity': quantity,
    };
  }

  // Жалпы баға (баға * сан)
  double get totalPrice => price * quantity;

  // Санды көбейту
  void increaseQuantity() {
    quantity++;
  }

  // Санды азайту (1-ден кем болмайды)
  void decreaseQuantity() {
    if (quantity > 1) {
      quantity--;
    }
  }
}