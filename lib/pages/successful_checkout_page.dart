import 'package:flutter/material.dart';

// Тапсырыс сәтті аяқталған бет - StatefulWidget, себебі бағалау және пікір жазу өзгереді
class SuccessfulCheckoutPage extends StatefulWidget {
  const SuccessfulCheckoutPage({super.key});

  @override
  State<SuccessfulCheckoutPage> createState() => _SuccessfulCheckoutPageState();
}

class _SuccessfulCheckoutPageState extends State<SuccessfulCheckoutPage> {
  double rating = 0;  // Пайдаланушы берген баға (0-ден 5-ке дейін)
  final reviewCtrl = TextEditingController();  // Пікір мәтінін басқарушы
  bool loading = false;  // Жүктеу күйі (жіберу батырмасы басылғанда)

  /// Пікір мен бағаны жіберу
  void submit() {
    // Баға берілмеген немесе пікір жазылмаған болса, қате хабарлама көрсету
    if (rating == 0 || reviewCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Баға мен пікір міндетті!'),  // Қате туралы хабарлама
          backgroundColor: Colors.red,  // Қызыл фон (қате түсі)
        ),
      );
      return;  // Функциядан шығу (жібермеу)
    }

    // Жүктеу күйін қосу (батырманы өшіру үшін)
    setState(() => loading = true);

    // Жіберу процесін кейінге қалдыру (имитация)
    Future.delayed(const Duration(milliseconds: 500), () {
      // Егер бет әлі көрсетіліп тұрса, негізгі бетке қайту
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    });
  }

  @override
  void dispose() {
    reviewCtrl.dispose();  // Контроллерді босату (жадтан босату)
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Тапсырыс қабылданды')  // AppBar тақырыбы
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),  // Барлық жағынан 20px ішкі кеңістік
        child: Column(
          children: [
            // СӘТТІ БЕЛГІСІ - жасыл дөңгелек ішінде галочка
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.green.shade100,  // Ашық жасыл фон
                shape: BoxShape.circle,  // Дөңгелек пішін
              ),
              child: const Icon(
                Icons.check,  // Галочка иконасы
                size: 60,
                color: Colors.green,  // Қою жасыл түс
              ),
            ),

            const SizedBox(height: 20),  // Арақашықтық

            // ҚҰТТЫҚТАУ МӘТІНІ
            const Text(
              'Тапсырыс сәтті!',
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold
              ),
            ),

            const SizedBox(height: 40),  // Үлкен арақашықтық

            // БАҒА БЕРУ БӨЛІМІ
            const Text(
              'Бағаңыз:',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500
              ),
            ),

            const SizedBox(height: 20),

            // 5 ЖҰЛДЫЗ - баға беру
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                // 5 жұлдызды жасау (индекс 0-ден 4-ке дейін)
                return GestureDetector(
                  onTap: () {
                    // Жұлдызды басқанда, бағаны орнату
                    // i = 0 -> rating = 1 (1 жұлдыз)
                    // i = 4 -> rating = 5 (5 жұлдыз)
                    setState(() => rating = i + 1);
                  },
                  child: Icon(
                    // Егер ағымдағы баға индекстен үлкен болса, толтырылған жұлдыз
                    // Мысалы: rating = 3, i < 3 (0,1,2) -> толтырылған
                    i < rating ? Icons.star : Icons.star_border,
                    size: 50,
                    color: Colors.amber,  // Сары түс
                  ),
                );
              }),
            ),

            const SizedBox(height: 40),

            // ПІКІР ЖАЗУ БӨЛІМІ
            const Text(
              'Пікіріңіз:',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500
              ),
            ),

            const SizedBox(height: 10),

            // ПІКІР ЖАЗУ ӨРІСІ (TextField)
            TextField(
              controller: reviewCtrl,  // Мәтінді басқарушы
              maxLines: 5,  // 5 жолға дейін (көп жолды мәтін)
              decoration: InputDecoration(
                hintText: 'Пікіріңізді жазыңыз...',  // Орын толтырғыш мәтін
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10)  // Дөңгелек бұрыштар
                ),
                filled: true,  // Фонды толтыру
                fillColor: Colors.grey.shade50,  // Ашық сұр фон
              ),
            ),

            const SizedBox(height: 40),

            // ЖІБЕРУ БАТЫРМАСЫ
            SizedBox(
              width: double.infinity,  // Толық ен
              height: 50,  // Тұрақты биіктік
              child: ElevatedButton(
                onPressed: loading ? null : submit,  // Жүктеу кезінде өшіру
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,  // Көк фон
                ),
                child: loading
                    ? const CircularProgressIndicator(
                  color: Colors.white,  // Ақ түсті жүктеу индикаторы
                )
                    : const Text(
                  'Жіберу',
                  style: TextStyle(
                      fontSize: 18,
                      color: Colors.white  // Ақ мәтін
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}