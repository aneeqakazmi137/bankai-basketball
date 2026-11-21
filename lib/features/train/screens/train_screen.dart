import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';

/// Train tab placeholder screen for BANKAI BASKETBALL.
class TrainScreen extends StatelessWidget {
  const TrainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.trainTitle)),
      body: const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.fitness_center, size: 48),
                SizedBox(height: 16),
                Text(AppStrings.trainSubtitle, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
