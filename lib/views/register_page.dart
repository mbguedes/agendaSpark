import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose(){
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView( // Importante para não cortar a tela ao abrir o teclado
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 60),
            Image.asset('assets/logo_spark.png', height: 180),
            const SizedBox(height: 16),
            const Text(
              'Criar Conta | Spark',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.white),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _nameController,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Nome Completo',
                labelStyle: TextStyle(color: Colors.white70),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'E-mail',
                labelStyle: TextStyle(color: Colors.white70),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Senha',
                labelStyle: TextStyle(color: Colors.white70),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Pegamos o texto do controlador
                String nomeUsuario = _nameController.text;

                showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text('Sucesso!'),
                      content: Text('Bem-vindo à Spark, $nomeUsuario!'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('OK'),
                        ),
                      ],
                    );
                  },
                );
              }, // Fechamento do onPressed
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Cadastrar', style: TextStyle(color: Colors.white)),
            ), // Fechamento do ElevatedButton
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Já tenho conta? Voltar ao Login',
                  style: TextStyle(color: Colors.white70)),
            ),
          ], // Fechamento do children: []
        ), // Fechamento da Column
      ), // Fechamento do SingleChildScrollView
    ); // Fechamento do Scaffold
  }
}