import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ParallaxDemo(),
    );
  }
}

class ParallaxDemo extends StatefulWidget {
  const ParallaxDemo({super.key});

  @override
  State<ParallaxDemo> createState() => _ParallaxDemoState();
}

class _ParallaxDemoState extends State<ParallaxDemo> {
  final ScrollController controller = ScrollController();
  double offset = 0; // how far the user has scrolled (in pixels)

  @override
  void initState() {
    super.initState();
    // Runs every time the user scrolls
    controller.addListener(() {
      setState(() => offset = controller.offset);
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Parallax Basic')),
      body: Stack(
        children: [
          // 1. BACKGROUND: moves at HALF the scroll speed
          Transform.translate(
            offset: Offset(0, -offset * 0.5),
            child: Container(
              height: 1500,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.orangeAccent, Colors.purple, Color(0xFF001133)],
                ),
              ),
              alignment: Alignment.topCenter,
              padding: const EdgeInsets.only(top: 40),
              child: const Icon(Icons.wb_sunny, size: 120, color: Colors.yellow),
            ),
          ),

          // 2. FOREGROUND: scrolls at normal speed
          ListView.builder(
            controller: controller,
            padding: const EdgeInsets.only(top: 250), // leaves the background visible at first
            itemCount: 20,
            itemBuilder: (context, index) {
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(child: Text('${index + 1}')),
                  title: Text('Item ${index + 1}'),
                  subtitle: const Text('Scroll to see the sun move slower'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}