import 'dart:math';  // Кездейсоқ сандар үшін
import 'package:flutter/material.dart';
import 'food_detail_page.dart';  // Тағам толық ақпарат беті
import '../models/food_model.dart';  // Тағам моделі
import '../services/json_loader_service.dart';  // JSON жүктеу сервисі
import '../widgets/food_card_widget.dart';  // Тағам карточкасы виджеті

// Меню беті - ұсынылатын және танымал тағамдарды көрсету
class MenuPage extends StatefulWidget {
  final Function(FoodModel)? onFoodTap;  // Тамақты басқанда шақырылатын функция
  const MenuPage({super.key, this.onFoodTap});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  List<FoodModel> foods = [];  // Барлық тағамдар
  List<FoodModel> recommended = [];  // Ұсынылатын тағамдар
  List<FoodModel> hot = [];  // Танымал тағамдар
  final loader = JsonLoaderService();  // JSON жүктеу сервисі
  final random = Random();  // Кездейсоқ сан генераторы

  @override
  void initState() {
    super.initState();
    _loadData();  // Деректерді жүктеу
  }

  // Деректерді жүктеу
  Future<void> _loadData() async {
    foods = await loader.loadFoods(context);  // Барлық тағамдарды жүктеу
    _updateLists();  // Тізімдерді жаңарту
  }

  // Тізімдерді жаңарту (рейтингі жоғары тағамдардан кездейсоқ таңдау)
  void _updateLists() {
    // Рейтингі >= 4.5 тағамдарды фильтрлеп, кездейсоқ реттеу
    final highRated = foods.where((f) => f.score >= 4.5).toList()..shuffle(random);

    setState(() {
      recommended = highRated.take(5).toList();  // Алғашқы 5-ін ұсынылатындарға
      hot = highRated.skip(5).take(5).toList();  // Келесі 5-ін танымалдарға
    });
  }

  // Тамақты басқанда өңдеу
  void _handleTap(FoodModel food) {
    if (widget.onFoodTap != null) {
      widget.onFoodTap!(food);  // Сырттан функция берілсе, соны шақыру
    } else {
      // Әйтпесе, тағам толық ақпарат бетіне өту
      Navigator.push(context, MaterialPageRoute(builder: (_) => FoodDetailPage(food: food)));
    }
  }

  // Көлденең тізімді құру
  Widget _buildHorizontalList(List<FoodModel> items) {
    return SizedBox(
      height: 350,  // Тұрақты биіктік
      child: ListView.builder(
        scrollDirection: Axis.horizontal,  // Көлденең скролл
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        itemBuilder: (_, i) => Container(
          width: 280,  // Әрбір элементтің ені
          margin: const EdgeInsets.only(right: 16),  // Оң жақтағы арақашықтық
          child: FoodCardWidget(
            food: items[i],
            onTap: () => _handleTap(items[i]),  // Басылғанда шақырылады
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => _updateLists(),  // Төмен тартқанда жаңарту
      child: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Мәзір', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold,color: Colors.white)),
          ),
          // Рекомендуемые бөлімі
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Ұсынылатындар', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500,color: Colors.white)),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _updateLists,  // Жаңарту батырмасы
                ),
              ],
            ),
          ),
          _buildHorizontalList(recommended),  // Ұсынылатын тағамдар тізімі

          const SizedBox(height: 30),

          // Горячие бөлімі
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Ыстық', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500,color: Colors.white)),
          ),
          _buildHorizontalList(hot),  // Танымал тағамдар тізімі

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}