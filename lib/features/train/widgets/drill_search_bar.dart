import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';

/// Search bar widget for filtering drills by title, description, or tags.
///
/// A single chalk line under the field, so search reads as writing a note on
/// the floor rather than another boxed control.
class DrillSearchBar extends ConsumerStatefulWidget {
  const DrillSearchBar({super.key});

  @override
  ConsumerState<DrillSearchBar> createState() => _DrillSearchBarState();
}

class _DrillSearchBarState extends ConsumerState<DrillSearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: ref.read(drillSearchQueryProvider),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.courtLineDark : AppColors.courtLineLight,
          ),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: AppColors.marigold, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: TextField(
              controller: _controller,
              onChanged: (value) {
                setState(() {});
                ref.read(drillSearchQueryProvider.notifier).setQuery(value);
              },
              style: AppTypography.bodyMedium.copyWith(color: primaryColor),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                hintText: 'Search drills, skills, goals...',
                hintStyle: AppTypography.bodyMedium.copyWith(
                  color: secondaryColor,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          if (_controller.text.isNotEmpty)
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: Icon(Icons.clear, size: 17, color: secondaryColor),
              onPressed: () {
                _controller.clear();
                ref.read(drillSearchQueryProvider.notifier).setQuery('');
              },
            ),
        ],
      ),
    );
  }
}
