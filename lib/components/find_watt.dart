import 'package:flutter/material.dart';

class FindWattPop extends StatelessWidget {
  const FindWattPop({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min, // Ensures the dialog doesn't take full height
      children: [
        Image.asset(
          'lib/assets/images/find-watt.png', // Corrected the path
          width: 300,
          height: 300,
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Close'),
        ),
      ],
    );
  }
}