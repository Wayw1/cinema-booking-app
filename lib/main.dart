import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/movie_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Инициализация Firebase с поддержкой Web
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyAqfmbdPtCyPGblsI7BaM8vpSzYH3Lc9fU",
  authDomain: "cbapp-practice.firebaseapp.com",
  projectId: "cbapp-practice",
  storageBucket: "cbapp-practice.firebasestorage.app",
  messagingSenderId: "697644958437",
  appId: "1:697644958437:web:0281e683f9dee0ecd4ca0c",
  measurementId: "G-TPPK2CDP5S"
    ),
  );
  
  // Анонимный вход
  try {
    await FirebaseAuth.instance.signInAnonymously();
    print("Успешный анонимный вход в Web!");
  } catch (e) {
    print("Ошибка Firebase Auth: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Кино Бронь',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.red,
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E1E1E),
          elevation: 0,
        ),
      ),
      home: MovieListScreen(),
    );
  }
}
