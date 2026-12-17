import 'package:flutter/material.dart';
import '../models/food_model.dart';  // Тамақ моделі
import '../models/cart_item_model.dart';  // Корзина элементі моделі
import '../services/shared_preferences_service.dart';  // Деректерді сақтау сервисі
import '../widgets/rating_stars_widget.dart';  // Жұлдызды рейтинг виджеті
import '../widgets/quantity_selector_widget.dart';  // Санды таңдау виджеті

// Тағамның толық ақпарат беті
class FoodDetailPage extends StatefulWidget {
  final FoodModel food;  // Көрсетілетін тағам

  const FoodDetailPage({super.key, required this.food});

  @override
  State<FoodDetailPage> createState() => _FoodDetailPageState();
}

class _FoodDetailPageState extends State<FoodDetailPage> {
  int qty = 1;  // Бастапқы сан
  final prefs = SharedPreferencesService();  // Сақтау сервисі

  // Корзинаға қосу
  Future<void> addToCart() async {
    final items = await prefs.getCartItems();  // Қазіргі корзинаны алу

    // Тамақ корзинада бар ма тексеру
    bool found = false;
    for (var item in items) {
      if (item.name == widget.food.name) {  // Аты бойынша салыстыру
        item.quantity += qty;  // Бар болса, санын көбейту
        found = true;
        break;
      }
    }

    // Егер жоқ болса, жаңа элемент қосу
    if (!found) {
      items.add(CartItemModel(
        name: widget.food.name,
        price: widget.food.price,
        imageUrl: widget.food.imageUrl,
        score: widget.food.score,
        quantity: qty,
      ));
    }

    await prefs.saveCartItems(items);  // Корзинаны сақтау
    if (!mounted) return;

    Navigator.pop(context, true);  // Бетті жауып, нәтиже қайтару (true - өзгерді)

    // Хабарлама көрсету
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Қосылды: ${widget.food.name} x$qty'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.food.name)),  // AppBar тақырыбы
      body: SingleChildScrollView(  // Скролл мүмкіндігі
        child: Column(
          children: [
            // Сурет
            Container(
              height: 300,
              width: double.infinity,
              color: Colors.grey[200],
              child: Image.asset(
                'assets/images/${widget.food.imageUrl}',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Center(  // Сурет жүктелмесе
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.image_not_supported, size: 50, color: Colors.grey[600]),
                      const Text('Сурет жоқ'),
                    ],
                  ),
                ),
              ),
            ),

            // Мәліметтер
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Аты + рейтинг
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                            widget.food.name,
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)
                        ),
                      ),
                      Row(
                        children: [
                          RatingStarsWidget(
                            rating: widget.food.score,
                            starSize: 24,
                          ),
                          const SizedBox(width: 5),
                          Text('(${widget.food.score.toStringAsFixed(1)})'),  // Сандық рейтинг
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  // Бағасы
                  Text(
                      '${widget.food.price.toStringAsFixed(0)} ₸',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)
                  ),

                  const SizedBox(height: 16),
                  const Text('Сипаттама:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(widget.food.remark, style: const TextStyle(fontSize: 16)),

                  const SizedBox(height: 32),

                  // Санын таңдау
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12)
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Саны:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        QuantitySelectorWidget(
                          quantity: qty,
                          onDecrease: () => setState(() => qty = qty > 1 ? qty - 1 : 1),  // Азайту (минимум 1)
                          onIncrease: () => setState(() => qty++),  // Көбейту
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Себетке қосу батырмасы
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: addToCart,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)
                          )
                      ),
                      child: const Text(
                          'Себетке қосу',
                          style: TextStyle(fontSize: 18, color: Colors.white)
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}