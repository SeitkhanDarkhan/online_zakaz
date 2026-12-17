import 'package:module_a2_tablet_function/widgets/rating_stars_widget.dart';
import 'package:flutter/material.dart';
import '../models/food_model.dart';

class FoodCardWidget extends StatelessWidget {
  final FoodModel food;
  final VoidCallback onTap;

  const FoodCardWidget({
    super.key,
    required this.food,
    required this.onTap,
  });


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: const Color(0xFF192943),
          border: Border.all(
            color: Colors.white12,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(10),
                  ),
                  image: DecorationImage(
                    image: AssetImage(
                      'assets/images/${food.imageUrl}',
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${food.price.toStringAsFixed(2)} ₸',
                    style: const TextStyle(
                      color: Color(0xFF4DDBA0),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  RatingStarsWidget(
                    rating: food.score,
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