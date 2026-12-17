import 'dart:async';  // Timer үшін (мерзімді тапсырмалар)
import 'package:flutter/material.dart';
import 'successful_checkout_page.dart';  // Тапсырыс сәтті аяқталған бет
import '../models/cart_item_model.dart';  // Корзина элементі моделі
import '../models/order_model.dart';      // Тапсырыс моделі

// Тапсырысты рәсімдеу беті - StatefulWidget, себебі тапсырыс мәртебесі өзгереді
class CheckoutPage extends StatefulWidget {
  final OrderModel order;  // Рәсімделетін тапсырыс

  const CheckoutPage({super.key, required this.order});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  late OrderModel order;  // Жергілікті тапсырыс (өзгеруі мүмкін)
  Timer? timer;  // Мерзімді таймер (әр 5 секунд сайын мәртебені жаңарту үшін)

  @override
  void initState() {
    super.initState();
    order = widget.order;  // Сырттан келген тапсырысты сақтау

    // Таймерді бастау - әр 5 секунд сайын тапсырыс мәртебесін жаңарту
    timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      // Егер бет әлі көрсетіліп тұрса, мәртебені жаңарту
      if (mounted) setState(() => order.updateStatus());
    });
  }

  // Тағамды тізімнен алып тастау (тек дайындалу кезеңінде ғана)
  void removeDish(int i) {
    // Егер тапсырыс мәртебесі 0 болмаса (дайындалу басталса), жоюға болмайды
    if (order.statusIndex != 0) return;

    setState(() {
      // Тапсырыстағы элементтердің көшірмесін алып, көрсетілген индекстегіні жою
      final items = List<CartItemModel>.from(order.items)..removeAt(i);

      // Жаңа тапсырыс құру (жаңартылған тізіммен және жалпы сомамен)
      order = OrderModel(
        id: order.id,  // Бұрынғы ID сақталады
        items: items,  // Жаңа тізім
        // Жалпы соманы қайта есептеу
        total: items.fold(0, (sum, item) => sum + item.totalPrice),
        date: order.date,  // Бұрынғы уақыт
        status: order.status,  // Бұрынғы мәртебе
        statusIndex: order.statusIndex,  // Бұрынғы мәртебе индексі
      );
    });
  }

  // Тағы тағам қосу - негізгі бетке қайту
  void addMore() => Navigator.of(context).popUntil((route) => route.isFirst);

  // Тапсырысты аяқтау
  void checkout() {
    // Растау диалогын көрсету
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Растау'),  // Диалог тақырыбы
        content: const Text('Тапсырысты аяқтау?'),  // Диалог мәтіні
        actions: [
          // Жоқ батырмасы
          TextButton(
              onPressed: () => Navigator.pop(context),  // Диалогты жабу
              child: const Text('Жоқ')
          ),
          // Иә батырмасы
          TextButton(
              onPressed: () {
                Navigator.pop(context);  // Диалогты жабу
                // Тапсырыс сәтті аяқталған бетке өту
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const SuccessfulCheckoutPage()
                    )
                );
              },
              child: const Text('Иә')
          ),
        ],
      ),
    );
  }

  // Мәртебе бойынша түс алу
  Color getColor(int? statusIndex) {
    if (statusIndex == null) return Colors.grey;  // Мәртебе жоқ болса, сұр

    // 0 - Заказ размещен (қызғылт сары)
    // 1 - Готовится (көк)
    // 2 - Подано (жасыл)
    return statusIndex == 0 ? Colors.orange : statusIndex == 1 ? Colors.blue : Colors.green;
  }

  @override
  void dispose() {
    // Таймерді тоқтату (жадтан босату үшін маңызды)
    timer?.cancel();
    super.dispose();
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
          'Тапсырыс беру',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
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

        child: Column(
          children: [
            // Тапсырыстағы тағамдар тізімі
            Expanded(
              child: ListView.builder(
                itemCount: order.items.length,
                itemBuilder: (BuildContext context, int index) {
                  final dish = order.items[index];
                  final color = getColor(order.statusIndex);

                  return Card(
                    color: const Color(0xFF192943),
                    margin: const EdgeInsets.all(8),
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),

                    child: Padding(
                      padding: const EdgeInsets.all(12),

                      child: Row(
                        children: [
                          // Тағам суреті
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              'assets/images/${dish.imageUrl}',
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                            ),
                          ),

                          const SizedBox(width: 16),

                          // Тағам ақпараты
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  dish.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  'Саны: ${dish.quantity}',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                // Мәртебе
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: color.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: color),
                                  ),
                                  child: Text(
                                    order.status ?? 'Статусы белгісіз',
                                    style: TextStyle(color: color),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Бағасы және жою батырмасы
                          Column(
                            children: [
                              Text(
                                '${dish.totalPrice.toStringAsFixed(2)} ₸',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),

                              if (order.statusIndex == 0)
                                IconButton(
                                  icon: const Icon(
                                    Icons.clear,
                                    color: Colors.redAccent,
                                  ),
                                  onPressed: () => removeDish(index),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Төменгі жолақ
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF101C32),
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withOpacity(0.15),
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                  ),
                ],
              ),

              child: Column(
                children: [
                  // Жалпы сома
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Жалпы сома:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      Text(
                        '${order.total.toStringAsFixed(2)} ₸',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4DDBA0),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Батырмалар
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: addMore,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF4D9AFF),
                            side: const BorderSide(
                              color: Color(0xFF4D9AFF),
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                          ),
                          child: const Text('Тағам қосу'),
                        ),
                      ),

                      const SizedBox(width: 16),

                      Expanded(
                        child: ElevatedButton(
                          onPressed: checkout,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF287BFF),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                          ),
                          child: const Text('Тапсырыс беру'),
                        ),
                      ),
                    ],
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