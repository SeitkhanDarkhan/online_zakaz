
import 'package:flutter/material.dart';

import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import 'checkout_page.dart';
import '../services/shared_preferences_service.dart';
import '../widgets/cart_item_widget.dart';
import '../widgets/bottom_total_bar_widget.dart';

// Корзина беті - StatefulWidget, себебі корзинадағы элементтер өзгеруі мүмкін
class CartPage extends StatefulWidget {
  final List<CartItemModel> cartItems;  // Сырттан келетін корзина элементтерінің тізімі

  const CartPage({super.key, required this.cartItems});  // Конструктор, cartItems міндетті

  @override
  State<CartPage> createState() => _CartPageState();  // State объектісін құру
}

class _CartPageState extends State<CartPage> {
  late List<CartItemModel> _cartItems;  // Жергілікті корзина элементтері тізімі (кейін инициализацияланады)
  final SharedPreferencesService _prefsService = SharedPreferencesService();  // Сақтау сервисінің экземпляры

  @override
  void initState() {
    super.initState();  // Ата-аналық initState шақыру
    // Сырттан келген тізімнің көшірмесін жасау (бастапқы мән)
    _cartItems = List<CartItemModel>.from(widget.cartItems);
  }

  // Жалпы бағаны есептейтін getter
  double get _totalPrice {
    // fold әдісі арқылы әрбір элементтің бағасын қосу
    return _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  // Корзинаны жаңартып, сақтау
  Future<void> _updateCart() async {
    await _prefsService.saveCartItems(_cartItems);  // SharedPreferences-ке сақтау
    setState(() {});  // Интерфейсті жаңарту
  }

  // Элемент санын өзгерту
  void _updateQuantity(int index, int delta) {
    if (delta > 0) {
      // Санды көбейту
      _cartItems[index].quantity += delta;
    } else {
      // Санды азайту
      final newQuantity = _cartItems[index].quantity + delta;
      if (newQuantity > 0) {
        // Егер сан 0-ден үлкен болса, жаңа санды орнату
        _cartItems[index].quantity = newQuantity;
      } else {
        // Егер сан 0 немесе теріс болса, элементті жою
        _cartItems.removeAt(index);
      }
    }
    _updateCart();  // Өзгерістерді сақтау
  }

  // Элементті жою
  void _removeItem(int index) {
    _cartItems.removeAt(index);  // Берілген индекстегі элементті жою
    _updateCart();  // Өзгерістерді сақтау
  }

  // Корзинаны толығымен тазалау
  void _clearCart() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(  // Диалог терезесін көрсету
        title: const Text('Себетті тазалау'),  // Диалог тақырыбы
        content: const Text('Себетіңіздегі барлық заттарды өшіріп тастағыңыз келетініне сенімдісіз бе?'),  // Диалог мәтіні
        actions: [  // Диалогтағы батырмалар
          TextButton(
            onPressed: () => Navigator.pop(context),  // Диалогты жабу (бас тарту)
            child: const Text('Болдырмау'),  // "Бас тарту" батырмасы
          ),
          TextButton(
            onPressed: () async {
              await _prefsService.clearCart();  // Корзинаны тазалау
              if (mounted) {  // Егер бет әлі көрсетіліп тұрса
                Navigator.pop(context);  // Диалогты жабу
                Navigator.pop(context);  // Корзина бетін жабу
              }
            },
            child: const Text(
              'Тазалау',
              style: TextStyle(color: Colors.red),  // Қызыл түсті мәтін
            ),
          ),
        ],
      ),
    );
  }

  // Тапсырысты растау
  void _submitOrder() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Тапсырысты растау'),  // Диалог тақырыбы
        content: Text('Жалпы сома: ${_totalPrice.toStringAsFixed(2)} ₸'),  // Жалпы соманы көрсету
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),  // Бас тарту
            child: const Text('Жоқ'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);  // Диалогты жабу

              // Жаңа тапсырыс құру
              final order = OrderModel(
                id: DateTime.now().millisecondsSinceEpoch.toString(),  // Уақыт бойынша бірегей ID
                items: List<CartItemModel>.from(_cartItems),  // Корзинадағы элементтердің көшірмесі
                total: _totalPrice,  // Жалпы сома
                date: DateTime.now(),  // Ағымдағы уақыт
              );

              await _prefsService.clearCart();  // Корзинаны тазалау

              if (mounted) {  // Егер бет әлі ашық болса
                Navigator.pushReplacement(  // Ағымдағы бетті ауыстыру
                  context,
                  MaterialPageRoute(
                    builder: (context) => CheckoutPage(order: order),  // Тапсырысты растау бетіне өту
                  ),
                );
              }
            },
            child: const Text('Иә'),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080D1A),

      appBar: AppBar(
        title: const Text(
          'Себет',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF101C32),
        foregroundColor: Colors.white,
        elevation: 0,

        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),

        actions: [
          if (_cartItems.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _clearCart,
            ),
        ],
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF080D1A),
              Color(0xFF142440),
              Color(0xFF050914),
            ],
          ),
        ),

        child: _cartItems.isEmpty
            ? const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.shopping_cart_outlined,
                size: 100,
                color: Colors.white54,
              ),
              SizedBox(height: 20),
              Text(
                'Себет бос',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        )

            : Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: _cartItems.length,
                itemBuilder: (context, index) {
                  final item = _cartItems[index];

                  return CartItemWidget(
                    item: item,
                    onRemove: () => _removeItem(index),
                    onDecrease: () =>
                        _updateQuantity(index, -1),
                    onIncrease: () =>
                        _updateQuantity(index, 1),
                  );
                },
              ),
            ),

            // Төменгі жалпы сома жолағы
            BottomTotalBarWidget(
              totalPrice: _totalPrice,
              buttonText: 'Тапсырыс беру',
              onButtonPressed: _submitOrder,
            ),
          ],
        ),
      ),
    );
  }

}