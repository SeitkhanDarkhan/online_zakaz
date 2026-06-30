import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import '../models/food_model.dart';
import '../models/category_model.dart';

class JsonLoaderService {
  Future<List<FoodModel>> loadFoods(BuildContext context) async {
    final foodsJson = await DefaultAssetBundle.of(context)
        .loadString('assets/json/food_menu.json');
    final List<dynamic> foodsList = json.decode(foodsJson);
    return foodsList.map((food) => FoodModel.fromJson(food)).toList();
  }

  Future<List<CategoryModel>> loadCategories(BuildContext context) async {
    final categoriesJson = await DefaultAssetBundle.of(context)
        .loadString('assets/json/food_type.json');
    final List<dynamic> categoriesList = json.decode(categoriesJson);
    return categoriesList.map((cat) => CategoryModel.fromJson(cat)).toList();
  }

}