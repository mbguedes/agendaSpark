import 'package:agendador_tarefas/views/login_page.dart';
import 'package:agendador_tarefas/views/home_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Import necessário
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const SparkApp());
}

class SparkApp extends StatelessWidget {
  const SparkApp({super.key});

  // Função para garantir que o usuário está na coleção 'users'
  Future<void> _syncUser(User user) async {
    await FirebaseFirestore.instance.collection('users').doc(user.email).set({
      'uid': user.uid,
      'email': user.email,
      'displayName': user.displayName,
      'photoURL': user.photoURL,
      'lastSeen': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spark | Agendador',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0D47A1)),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }

          if (snapshot.hasData && snapshot.data != null) {
            // Registra/Atualiza o usuário antes de entrar na Home
            _syncUser(snapshot.data!);
            return const HomePage();
          }

          return const LoginPage();
        },
      ),
    );
  }
}