import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ShimmerDemo(),
    );
  }
}

class ShimmerDemo extends StatefulWidget {
  const ShimmerDemo({super.key});

  @override
  State<ShimmerDemo> createState() => _ShimmerDemoState();
}

class _ShimmerDemoState extends State<ShimmerDemo> {
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // Pretend we are loading data from the internet for 3 seconds
  void loadData() {
    setState(() => isLoading = true);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => isLoading = false);
    });
  }

  // What the user sees while loading
  Widget buildShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,       // resting gray
      highlightColor: Colors.grey.shade100,  // light band that sweeps across
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Image placeholder
          Container(
            height: 150,
            width: 150,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          const SizedBox(height: 20),
          // Text placeholders
          Container(height: 15, width: 200, color: Colors.white),
          const SizedBox(height: 10),
          Container(height: 15, width: 150, color: Colors.white),
        ],
      ),
    );
  }

  // What the user sees after loading finishes
  Widget buildContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 150,
          width: 150,
          decoration: BoxDecoration(
            color: Colors.blue,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(Icons.image, color: Colors.white, size: 60),
        ),
        const SizedBox(height: 20),
        const Text('Product Title', style: TextStyle(fontSize: 18)),
        const SizedBox(height: 10),
        const Text('Loaded successfully!'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shimmer Basic')),
      body: Center(
        child: isLoading ? buildShimmer() : buildContent(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: loadData,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}