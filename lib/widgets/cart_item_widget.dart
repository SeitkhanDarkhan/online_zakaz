import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';

class CartItemWidget extends StatelessWidget {
  final CartItemModel item;
  final VoidCallback onRemove;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const CartItemWidget({
    super.key,
    required this.item,
    required this.onRemove,
    required this.onDecrease,
    required this.onIncrease,
  });


  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF192943),
      margin: const EdgeInsets.all(8),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(
          color: Colors.white12,
        ),
      ),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            'assets/images/${item.imageUrl}',
            width: 50,
            height: 50,
            fit: BoxFit.cover,
          ),
        ),

        title: Text(
          item.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(
          '${item.price.toStringAsFixed(2)} ₸ x ${item.quantity} = ${item.totalPrice.toStringAsFixed(2)} ₸',
          style: const TextStyle(
            color: Color(0xFF4DDBA0),
          ),
        ),

        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(
                Icons.remove,
                color: Colors.white70,
              ),
              onPressed: onDecrease,
            ),

            Text(
              '${item.quantity}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),

            IconButton(
              icon: const Icon(
                Icons.add,
                color: Color(0xFF4D9AFF),
              ),
              onPressed: onIncrease,
            ),

            IconButton(
              icon: const Icon(
                Icons.delete,
                color: Colors.redAccent,
              ),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }

}