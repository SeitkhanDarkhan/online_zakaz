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
      backgroundColor: const Color(0xFF080D1A),

      appBar: AppBar(
        backgroundColor: const Color(0xFF101C32),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Тапсырыс қабылданды',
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

        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            children: [
              // СӘТТІ БЕЛГІСІ
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFF4DDBA0).withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF4DDBA0),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.check,
                  size: 60,
                  color: Color(0xFF4DDBA0),
                ),
              ),

              const SizedBox(height: 20),

              // ҚҰТТЫҚТАУ МӘТІНІ
              const Text(
                'Тапсырыс сәтті!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 40),

              // БАҒА БЕРУ
              const Text(
                'Бағаңыз:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 20),

              // 5 ЖҰЛДЫЗ
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  return GestureDetector(
                    onTap: () {
                      setState(() => rating = i + 1);
                    },
                    child: Icon(
                      i < rating
                          ? Icons.star
                          : Icons.star_border,
                      size: 50,
                      color: Colors.amber,
                    ),
                  );
                }),
              ),

              const SizedBox(height: 40),

              // ПІКІР ЖАЗУ
              const Text(
                'Пікіріңіз:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 10),

              // ПІКІР ӨРІСІ
              TextField(
                controller: reviewCtrl,
                maxLines: 5,
                style: const TextStyle(
                  color: Colors.white,
                ),
                decoration: InputDecoration(
                  hintText: 'Пікіріңізді жазыңыз...',
                  hintStyle: const TextStyle(
                    color: Colors.white54,
                  ),
                  filled: true,
                  fillColor: const Color(0xFF192943),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFF304766),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFF4D9AFF),
                      width: 2,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // ЖІБЕРУ БАТЫРМАСЫ
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: loading ? null : submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF287BFF),
                    disabledBackgroundColor: Colors.blueGrey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: loading
                      ? const CircularProgressIndicator(
                    color: Colors.white,
                  )
                      : const Text(
                    'Жіберу',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}