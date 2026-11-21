import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';

/// Challenges tab placeholder screen for BANKAI BASKETBALL.
class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.challengesTitle)),
      body: const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.emoji_events_outlined, size: 48),
                SizedBox(height: 16),
                Text(
                  AppStrings.challengesSubtitle,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
