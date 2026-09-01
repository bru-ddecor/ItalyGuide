import 'package:flutter/material.dart';
import 'package:italyguide/screens/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // BARRA DO TOPO
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 122, 6, 41),
        centerTitle: true,
        title: const Text(
          "Guia Turístico Itália",
          style: TextStyle(fontSize: 16, color: Colors.white),
        ),
      ),

      // CONTEÚDO DA TELA
      body: Padding(
        padding: const EdgeInsets.only(top: 100, left: 16, right: 16),
        child: Column(
          children: [
            // EMAIL
            TextFormField(
              decoration: const InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            // SENHA
            TextFormField(
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Senha",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            // BOTÃO ENTRAR
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 155, 6, 51),
                foregroundColor: Colors.white,
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Helvetica',
                ),
              ),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) =>  HomeScreen()),
                );
              },
              child: const Text("Entrar"),
            ),
          ],
        ),
      ),

      // IMAGEM FIXA NO RODAPÉ
      bottomNavigationBar: SizedBox(
        height: 165,
        width: double.infinity,
        child: Image.asset(
          'bancoimagens/rodapeguiaitalia.png',
          width: double.infinity,
          fit: BoxFit.cover,
          alignment: Alignment.bottomCenter,
        ),
      ),
    );
  }
}
