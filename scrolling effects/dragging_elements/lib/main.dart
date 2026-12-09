import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DragDemo(),
    );
  }
}

class DragDemo extends StatefulWidget {
  const DragDemo({super.key});

  @override
  State<DragDemo> createState() => _DragDemoState();
}

class _DragDemoState extends State<DragDemo> {
  String message = 'Drag the blue box into the target';
  bool dropped = false;

  // The box the user drags (reused for the "in place" and "dragging" looks)
  Widget buildBox(Color color, String text) {
    return Container(
      width: 100,
      height: 100,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          decoration: TextDecoration.none, // removes yellow underline in feedback
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dragging Basic')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Text(message, style: const TextStyle(fontSize: 18)),

            // 1. DRAGGABLE: the thing you pick up
            if (!dropped)
              Draggable<String>(
                data: 'Hello Flutter', // payload carried to the target
                feedback: Material(
                  color: Colors.transparent,
                  child: buildBox(Colors.blue.withOpacity(0.7), 'Dragging'),
                ), // what follows your finger
                childWhenDragging:
                    buildBox(Colors.grey, 'Moved'), // what stays behind
                child: buildBox(Colors.blue, 'Drag me'), // normal look
              )
            else
              const SizedBox(height: 100),

            // 2. DRAGTARGET: the zone where you can drop
            DragTarget<String>(
              onAcceptWithDetails: (details) {
                setState(() {
                  message = 'Dropped: ${details.data}';
                  dropped = true;
                });
              },
              builder: (context, candidateData, rejectedData) {
                // candidateData is not empty while an item hovers over the target
                final isHovering = candidateData.isNotEmpty;
                return Container(
                  width: 160,
                  height: 160,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: dropped
                        ? Colors.green
                        : (isHovering ? Colors.orange : Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.black54, width: 2),
                  ),
                  child: Text(
                    dropped ? 'Success!' : 'Drop here',
                    style: const TextStyle(fontSize: 18),
                  ),
                );
              },
            ),

            // Reset button
            ElevatedButton(
              onPressed: () {
                setState(() {
                  message = 'Drag the blue box into the target';
                  dropped = false;
                });
              },
              child: const Text('Reset'),
            ),
          ],
        ),
      ),
    );
  }
}