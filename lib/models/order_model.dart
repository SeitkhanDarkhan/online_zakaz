import '../models/cart_item_model.dart';  // Корзина элементі моделі

// Тапсырыс моделі
class OrderModel {
  final String id;  // Тапсырыс идентификаторы
  final List<CartItemModel> items;  // Тапсырыстағы элементтер
  final double total;  // Жалпы сома
  final DateTime date;  // Тапсырыс уақыты
  String? status;  // Тапсырыс мәртебесі
  int? statusIndex;  // Мәртебе индексі (0,1,2)

  // Конструктор
  OrderModel({
    required this.id,
    required this.items,
    required this.total,
    required this.date,
    this.status = 'Тапсырыс берілді',  // Бастапқы мәртебе
    this.statusIndex = 0,  // Бастапқы индекс 0
  });

  // JSON-нан OrderModel құру
  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List;  // Элементтер тізімін алу
    // Әрбір элементті CartItemModel-ге айналдыру
    final items = itemsJson.map((itemJson) => CartItemModel.fromJson(itemJson)).toList();

    return OrderModel(
      id: json['id'] ?? '',
      items: items,
      total: double.tryParse(json['total'].toString()) ?? 0.0,
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),  // Уақытты парсингтеу
      status: json['status'],
      statusIndex: json['status_index'],
    );
  }

  // OrderModel-ді JSON-ға түрлендіру
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'items': items.map((item) => item.toJson()).toList(),  // Әрбір элементті JSON-ға
      'total': total,
      'date': date.toIso8601String(),  // Уақытты ISO форматқа
      'status': status,
      'status_index': statusIndex,
    };
  }

  // Мәртебені жаңарту (келесі кезеңге өту)
  void updateStatus() {
    if (statusIndex! < 2) {  // Егер соңғы мәртебе болмаса
      statusIndex = statusIndex! + 1;  // Индексті көбейту
      status = _getStatusText(statusIndex!);  // Жаңа мәртебе мәтінін алу
    }
  }

  // Индекс бойынша мәртебе мәтінін алу
  String _getStatusText(int index) {
    switch (index) {
      case 0:
        return 'Тапсырыс берілді';  // Тапсырыс орналастырылды
      case 1:
        return 'Дайындалуда';  // Дайындалуда
      case 2:
        return 'Жіберілді';  // Берілді
      default:
        return 'Тапсырыс берілді';
    }
  }
}