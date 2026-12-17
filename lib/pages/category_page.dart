import 'package:flutter/material.dart';
import 'food_detail_page.dart';  // Тамақ толық ақпарат беті
import '../models/food_model.dart';  // Тамақ моделі
import '../models/category_model.dart';  // Категория моделі
import '../services/json_loader_service.dart';  // JSON жүктеу сервисі
import '../services/shared_preferences_service.dart';  // Деректерді сақтау сервисі
import '../widgets/rating_stars_widget.dart';  // Жұлдызды рейтинг виджеті

// Категория беті - категориялар мен тағамдарды көрсету
class CategoryPage extends StatefulWidget {
  final Function(FoodModel)? onFoodTap;  // Тамақты басқанда шақырылатын функция (опционалды)
  const CategoryPage({super.key, this.onFoodTap});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  List<CategoryModel> cats = [];  // Категориялар тізімі
  List<FoodModel> foods = [];  // Барлық тағамдар тізімі
  String? selCat;  // Таңдалған категория ID-і
  Map<String, int> qty = {};  // Тағамдар саны (аты бойынша)

  final loader = JsonLoaderService();  // JSON жүктеу сервисі
  final prefs = SharedPreferencesService();  // Деректерді сақтау сервисі

  @override
  void initState() {
    super.initState();
    _loadData();  // Деректерді жүктеу
  }

  // Деректерді жүктеу
  Future<void> _loadData() async {
    cats = await loader.loadCategories(context);  // Категорияларды жүктеу
    foods = await loader.loadFoods(context);  // Тағамдарды жүктеу
    qty = await prefs.getQuantities();  // Сақталған сандарды жүктеу
    if (cats.isNotEmpty) selCat = cats[0].id;  // Бірінші категорияны таңдау
    setState(() {});  // Интерфейсті жаңарту
  }

  // Сандарды сақтау
  Future<void> _saveQty() => prefs.saveQuantities(qty);

  // Санды өзгерту
  void _updateQty(String name, int delta) {
    setState(() {
      final cur = qty[name] ?? 0;  // Ағымдағы сан (жоқ болса 0)
      if (cur + delta > 0) {
        qty[name] = cur + delta;  // Жаңа санды орнату
      } else {
        qty.remove(name);  // 0 болса, жою
      }
    });
    _saveQty();  // Өзгерістерді сақтау
  }

  // Тамақты басқанда өңдеу
  void _handleTap(FoodModel food) {
    if (widget.onFoodTap != null) {
      widget.onFoodTap!(food);  // Егер сырттан функция берілсе, соны шақыру
    } else {
      // Әйтпесе, тамақ толық ақпарат бетіне өту
      Navigator.push(context, MaterialPageRoute(builder: (_) => FoodDetailPage(food: food)));
    }
  }


  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Column(
        children: [
          // Бет тақырыбы
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Санаттар',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),

          Expanded(
            child: Row(
              children: [
                // СОЛ ЖАҚ - Категориялар тізімі
                Container(
                  width: 160,
                  decoration: BoxDecoration(
                    color: const Color(0xFF101C32),
                    border: Border(
                      right: BorderSide(
                        color: Colors.white.withOpacity(0.15),
                      ),
                    ),
                  ),
                  child: ListView.builder(
                    itemCount: cats.length,
                    itemBuilder: (_, i) {
                      final c = cats[i];
                      final isSel = selCat == c.id;

                      return GestureDetector(
                        onTap: () => setState(() => selCat = c.id),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: isSel
                                ? const Color(0xFF24466F)
                                : const Color(0xFF101C32),
                            border: Border(
                              left: BorderSide(
                                color: isSel
                                    ? const Color(0xFF4D9AFF)
                                    : Colors.transparent,
                                width: 4,
                              ),
                            ),
                          ),
                          child: Text(
                            c.name,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: isSel
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSel
                                  ? Colors.white
                                  : Colors.white70,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // ОҢ ЖАҚ - Тағамдар тізімі
                Expanded(
                  child: selCat == null
                      ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF4D9AFF),
                    ),
                  )
                      : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: foods
                        .where((f) => f.typeId == selCat)
                        .length,
                    itemBuilder: (_, i) {
                      final f = foods
                          .where((f) => f.typeId == selCat)
                          .toList()[i];

                      final quantity = qty[f.name] ?? 0;

                      return GestureDetector(
                        onTap: () => _handleTap(f),
                        child: Card(
                          color: const Color(0xFF192943),
                          margin: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(
                                'assets/images/${f.imageUrl}',
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                              ),
                            ),
                            title: Text(
                              f.name,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  '${f.price.toStringAsFixed(0)} ₸',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: Color(0xFF4DDBA0),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  f.remark,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.white70,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                RatingStarsWidget(
                                  rating: f.score,
                                  starSize: 20,
                                ),
                              ],
                            ),
                            trailing: quantity > 0
                                ? SizedBox(
                              width: 120,
                              child: Row(
                                mainAxisAlignment:
                                MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                      color: Colors.white70,
                                    ),
                                    iconSize: 28,
                                    onPressed: () =>
                                        _updateQty(f.name, -1),
                                  ),
                                  Text(
                                    '$quantity',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.add_circle_outline,
                                      color: Color(0xFF4D9AFF),
                                    ),
                                    iconSize: 28,
                                    onPressed: () =>
                                        _updateQty(f.name, 1),
                                  ),
                                ],
                              ),
                            )
                                : IconButton(
                              icon: const Icon(
                                Icons.add_circle_outline,
                                color: Color(0xFF4D9AFF),
                              ),
                              iconSize: 32,
                              onPressed: () =>
                                  _updateQty(f.name, 1),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}