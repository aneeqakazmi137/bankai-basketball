import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/widgets/bankai_empty_state.dart';

/// Progress tab placeholder screen for BANKAI BASKETBALL.
///
/// Follows PRD section 11.9 and Phase 2 design guidelines.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.progressTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: const BankaiEmptyState(
              icon: Icons.bar_chart,
              title: AppStrings.progressTitle,
              description: AppStrings.progressSubtitle,
            ),
          ),
        ),
      ),
    );
  }
}
