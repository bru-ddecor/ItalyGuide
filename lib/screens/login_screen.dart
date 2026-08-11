import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 122, 6, 41),
        title: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              "Seja bem-vindo!",
              style: TextStyle(fontSize: 16, color: Colors.white),
            ),
          ],
        ),
      ),


      body: Column(
        
        children: [
        Padding(
          padding: const EdgeInsets.only(top: 100.0, left: 16.0, right: 16.0), 
          child: TextFormField(
            decoration: InputDecoration(
              labelText: "Email",
              border: OutlineInputBorder(), 
              ), 
        ),
        ),

        Padding(
          padding: const EdgeInsets.only(top: 20.0, left: 16.0, right: 16.0),
          child: TextFormField(
            decoration: const InputDecoration(
              labelText: "Senha",
              border: OutlineInputBorder(),
            ),
          ),
        ),


      Padding(
          padding: const EdgeInsets.only(top: 20.0, left: 16.0, right: 16.0),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 155, 6, 51),
              foregroundColor: Colors.white,
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, fontFamily: 'Helvetica'),
            ),
            onPressed: () {
              // ação
            },
            child: const Text("Entrar"),
          ),
        ),

          Padding(
          padding: const EdgeInsets.only(top: 20.0, left: 16.0, right: 16.0),
          child: Image.asset(
            'bancoimagens/rodapeguiaitalia.png',
            height: 100, alignment: Alignment.center,
          ),
        ),

           
          
       
      
        SizedBox(height: 100, width: double.maxFinite, ),
        ],
      ),
      
    );
  }
}
