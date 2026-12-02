import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> name = {
    "Ubaid GUL",
    "Ali Raza",
    "Bakhti Ali",
    "Ahsan Ali",
    "Spen Khan",
    "Awais ALi",
    "Hamza",
    "Bilal",
    "Asad",
    "Shahbaz",
  }.toList();
  final List<int> rollno = {11, 12, 13, 14, 15, 16, 17, 18, 19, 20}.toList();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bottom Navigation with GridView')),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8.0,
            mainAxisSpacing: 8.0,
          ),
          itemCount: 8, // Number of items in the grid
          itemBuilder: (context, index) {
            return Container(
              color: Colors.deepPurple,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    child: Text(
                      name[index][0], // Display the first letter of the name
                      style: const TextStyle(
                        fontSize: 24,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Name: ${name[index]}',
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Roll No: ${rollno[index]}',
                    style: const TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
