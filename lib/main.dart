import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:my_project_new/forgetPassword/firstReset.dart';
import 'package:my_project_new/home.dart';
import 'package:my_project_new/login.dart';
import 'package:my_project_new/register.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MainApp());
}

class MainApp extends StatelessWidget {
  MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      routes: {
        'login': (context) => Login(),
        'register': (context) => Register(),
        'home': (context) =>  Home(),
        'forgetPassword':(context)=> FirstReset(),
      },
      theme: ThemeData(
        primaryColor: Color.fromARGB(255, 5, 58, 55),
        useMaterial3: false,
      ),
      home: Login(),
    );
  }
}
