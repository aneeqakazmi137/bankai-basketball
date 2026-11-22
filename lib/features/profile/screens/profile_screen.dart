import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/widgets/bankai_empty_state.dart';

/// Profile tab placeholder screen for BANKAI BASKETBALL.
///
/// Follows PRD section 11.10 and Phase 2 design guidelines.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.profileTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: const BankaiEmptyState(
              icon: Icons.person_outline,
              title: AppStrings.profileTitle,
              description: AppStrings.profileSubtitle,
            ),
          ),
        ),
      ),
    );
  }
}
