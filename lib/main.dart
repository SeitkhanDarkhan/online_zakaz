import 'package:flutter/material.dart';
import 'pages/home_page.dart';
// GitHub update test
void main() {
  // Flutter-дің ішкі жүйелері толық іске қосылғанына көз жеткізу
  // Бұл әсіресе JSON және SharedPreferences-пен жұмыс істегенде маңызды
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Online Zakaz',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true, // Қазіргі заманғы дизайн үшін
        scaffoldBackgroundColor: Colors.white,
      ),
      // Басты бет - HomePage
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}