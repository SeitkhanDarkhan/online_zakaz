import 'package:flutter/material.dart';

class RatingStarsWidget extends StatelessWidget {
  final double rating;
  final double starSize;

  const RatingStarsWidget({
    super.key,
    required this.rating,
    this.starSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          Icons.star,
          size: starSize,
          color: index < rating ? Colors.amber : Colors.grey,
        );
      }),
    );
  }
}