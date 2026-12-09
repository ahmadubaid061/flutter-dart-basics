import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: BubbleDemo(),
    );
  }
}

// Holds the settings of one bubble
class Bubble {
  final double x;       // horizontal position (0.0 = left, 1.0 = right)
  final double size;    // diameter in pixels
  final int speed;      // 1, 2 or 3 (higher = rises faster)
  final double offset;  // starting point, so bubbles don't move together

  Bubble(this.x, this.size, this.speed, this.offset);
}

class BubbleDemo extends StatefulWidget {
  const BubbleDemo({super.key});

  @override
  State<BubbleDemo> createState() => _BubbleDemoState();
}

class _BubbleDemoState extends State<BubbleDemo>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  final Random random = Random();
  late List<Bubble> bubbles;

  @override
  void initState() {
    super.initState();

    // Create 20 random bubbles
    bubbles = List.generate(20, (_) {
      return Bubble(
        random.nextDouble(),             // x
        20 + random.nextDouble() * 40,   // size between 20 and 60
        1 + random.nextInt(3),           // speed 1, 2 or 3
        random.nextDouble(),             // offset
      );
    });

    // Goes from 0.0 to 1.0 in 10 seconds, then repeats forever
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bubbles Basic')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.lightBlueAccent, Color(0xFF001133)],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;

            // Rebuilds on every animation tick
            return AnimatedBuilder(
              animation: controller,
              builder: (context, child) {
                return SizedBox.expand(
                  child: Stack(
                    children: bubbles.map((b) {
                      // progress: 0.0 = bottom, 1.0 = top
                      final progress =
                          (controller.value * b.speed + b.offset) % 1.0;

                      // Move from below the screen to above the screen
                      final top = height - progress * (height + b.size);

                      // Gentle left-right wobble
                      final sway = sin(progress * 2 * pi * 2) * 15;

                      return Positioned(
                        left: b.x * (width - b.size) + sway,
                        top: top,
                        child: Container(
                          width: b.size,
                          height: b.size,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.15),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.7),
                              width: 1.5,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}