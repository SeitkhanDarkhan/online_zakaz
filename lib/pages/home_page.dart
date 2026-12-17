import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';  // Деректерді сақтау
import 'dart:convert';  // JSON конвертациясы

import 'menu_page.dart';  // Меню беті
import 'category_page.dart';  // Категориялар беті
import 'cart_page.dart';  // Корзина беті
import 'food_detail_page.dart';  // Тағам толық ақпарат беті
import '../models/food_model.dart';  // Тағам моделі
import '../models/cart_item_model.dart';  // Корзина элементі моделі

// Негізгі бет - төменгі навигация бар
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;  // Таңдалған бет индексі (0 - Меню, 1 - Категории)
  List<CartItemModel> _cartItems = [];  // Корзина элементтері

  @override
  void initState() {
    super.initState();
    _loadCart();  // Корзинаны жүктеу
  }

  // Корзинаны SharedPreferences-тен жүктеу
  Future<void> _loadCart() async {
    final prefs = await SharedPreferences.getInstance();  // SharedPreferences экземпляры
    final cartJson = prefs.getString('cart');  // 'cart' кілті бойынша JSON мәтінін алу

    if (cartJson != null && cartJson.isNotEmpty) {
      try {
        final List<dynamic> cartList = json.decode(cartJson);  // JSON-ды декодтау
        setState(() {
          // Әрбір элементті CartItemModel-ге айналдыру
          _cartItems = cartList.map((item) => CartItemModel.fromJson(item)).toList();
        });
      } catch (e) {
        // Қате болса, бос тізім
        setState(() {
          _cartItems = [];
        });
      }
    } else {
      setState(() {
        _cartItems = [];
      });
    }
  }

  // Тағам толық ақпарат бетін ашу
  Future<void> _openFoodDetail(FoodModel food) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FoodDetailPage(food: food),  // Тағам бетіне өту
      ),
    );

    // Егер корзина өзгерсе (result == true), қайта жүктеу
    if (result == true) {
      _loadCart();
    }
  }

  // Төменгі навигациядағы элементті басқанда
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;  // Таңдалған индексті өзгерту
    });
  }

  @override

  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080D1A),

      appBar: AppBar(
        backgroundColor: const Color(0xFF101C32),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Online Zakaz',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          CartPage(cartItems: _cartItems),
                    ),
                  ).then((_) => _loadCart());
                },
              ),
              if (_cartItems.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      _cartItems.length.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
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
        child: _selectedIndex == 0
            ? MenuPage(onFoodTap: _openFoodDetail)
            : CategoryPage(onFoodTap: _openFoodDetail),
      ),

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF101C32),
        selectedItemColor: const Color(0xFF4D9AFF),
        unselectedItemColor: Colors.white54,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Мәзір',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: 'Санаттар',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }

}