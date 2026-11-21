import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';

/// Progress tab placeholder screen for BANKAI BASKETBALL.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.progressTitle)),
      body: const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.bar_chart, size: 48),
                SizedBox(height: 16),
                Text(AppStrings.progressSubtitle, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
