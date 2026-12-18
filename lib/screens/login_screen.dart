import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  bool isLoginMode = true;
  bool isBusy = false;
  String message = '';

  void openHomeScreen() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => HomeScreen()),
    );
  }

  Future<void> submit() async {
    String name = nameController.text;
    String email = emailController.text;
    String password = passwordController.text;

    if (!isLoginMode && name.isEmpty) {
      setState(() => message = 'Please enter your name.');
      return;
    }
    if (!email.contains('@')) {
      setState(() => message = 'Please enter a valid email.');
      return;
    }
    if (password.length < 6) {
      setState(() => message = 'Password must be at least 6 characters.');
      return;
    }

    setState(() {
      isBusy = true;
      message = '';
    });

    try {
      if (isLoginMode) {
        await AuthService.signIn(email, password);
      } else {
        await AuthService.register(name, email, password);
      }
      openHomeScreen();
    } on FirebaseAuthException catch (error) {
      setState(() {
        isBusy = false;
        message = AuthService.readableError(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(24),
          children: [
            SizedBox(height: 40),
            Center(
              child: Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.fitness_center,
                  size: 48,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(height: 24),
            Center(
              child: Text(
                isLoginMode ? 'Welcome back' : 'Create your account',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 8),
            Center(
              child: Text(
                isLoginMode
                    ? 'Sign in to see your workouts'
                    : 'Start tracking your training',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            SizedBox(height: 28),

            if (!isLoginMode)
              Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),

            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.mail),
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            SizedBox(height: 14),

            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),

            if (message.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 14),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.red),
                ),
              ),

            SizedBox(height: 22),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: isBusy ? null : submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  isBusy
                      ? 'Please wait...'
                      : (isLoginMode ? 'Sign in' : 'Create account'),
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  isLoginMode = !isLoginMode;
                  message = '';
                });
              },
              child: Text(
                isLoginMode
                    ? 'New here? Create an account'
                    : 'Already have an account? Sign in',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
