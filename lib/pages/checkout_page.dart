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
        title: const Text('Подтверждение'),  // Диалог тақырыбы
        content: const Text('Завершить заказ?'),  // Диалог мәтіні
        actions: [
          // Жоқ батырмасы
          TextButton(
              onPressed: () => Navigator.pop(context),  // Диалогты жабу
              child: const Text('Нет')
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
              child: const Text('Да')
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
      appBar: AppBar(
          title: const Text('Оформление заказа')  // AppBar тақырыбы
      ),
      body: Column(
        children: [
          // Тапсырыстағы тағамдар тізімі
          Expanded(
            child: ListView.builder(
              itemCount: order.items.length,  // Тағамдар саны
              itemBuilder: (BuildContext context, int index) {
                final dish = order.items[index];  // Ағымдағы тағам
                final color = getColor(order.statusIndex);  // Мәртебе бойынша түс

                return Card(
                  margin: const EdgeInsets.all(8),  // Сыртқы кеңістік
                  child: Padding(
                    padding: const EdgeInsets.all(12),  // Ішкі кеңістік
                    child: Row(
                      children: [
                        // Тағам суреті
                        Image.asset(
                          'assets/images/${dish.imageUrl}',
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),

                        const SizedBox(width: 16),  // Арақашықтық

                        // Тағам ақпараты (аты, саны, мәртебе)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  dish.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16
                                  )
                              ),
                              const SizedBox(height: 4),
                              Text('Количество: ${dish.quantity}'),  // Саны
                              const SizedBox(height: 4),
                              // Мәртебе контейнері
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4
                                ),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.1),  // Мөлдір фон
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: color),  // Түсті жиек
                                ),
                                child: Text(
                                  order.status ?? 'Статус белгісіз',  // Мәртебе мәтіні
                                  style: TextStyle(color: color),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Бағасы және жою батырмасы
                        Column(
                          children: [
                            // Жалпы баға (баға * сан)
                            Text(
                              '${dish.totalPrice.toStringAsFixed(2)} ₸',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16
                              ),
                            ),

                            // Егер тапсырыс әлі дайындалмаса (мәртебе 0), жою батырмасын көрсету
                            if (order.statusIndex == 0)
                              IconButton(
                                icon: const Icon(
                                    Icons.clear,
                                    color: Colors.red
                                ),
                                onPressed: () => removeDish(index),  // Тағамды жою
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

          // Төменгі жолақ (жалпы сома және батырмалар)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                  top: BorderSide(color: Colors.grey.shade300)  // Жоғарғы шекара
              ),
              boxShadow: [
                BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    blurRadius: 5  // Көлеңке
                )
              ],
            ),
            child: Column(
              children: [
                // Жалпы сома
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                        'Общая сумма:',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold
                        )
                    ),
                    Text(
                      '${order.total.toStringAsFixed(2)} ₸',  // Жалпы сома
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),  // Арақашықтық

                // Батырмалар
                Row(
                  children: [
                    // "Тағам қосу" батырмасы (жиектелген)
                    Expanded(
                      child: OutlinedButton(
                          onPressed: addMore,  // Негізгі бетке қайту
                          child: const Text('Добавить блюдо')
                      ),
                    ),

                    const SizedBox(width: 16),  // Арақашықтық

                    // "Тапсырысты рәсімдеу" батырмасы (толтырылған)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: checkout,  // Тапсырысты аяқтау
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue  // Көк фон
                        ),
                        child: const Text(
                            'Оформить заказ',
                            style: TextStyle(color: Colors.white)  // Ақ мәтін
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}