import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';

/// A bundled basketball photograph with a plum scrim, so text stays readable
/// on top of it in both themes.
class BankaiPhoto extends StatelessWidget {
  const BankaiPhoto({
    required this.asset,
    this.width,
    this.height,
    this.borderRadius,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.scrimOpacity = 0.75,
    this.child,
    super.key,
  });

  final String asset;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final BoxFit fit;
  final Alignment alignment;

  /// Strength of the plum wash at the bottom of the photo, from 0 to 1.
  final double scrimOpacity;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? AppSpacing.roundedMd,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              asset,
              fit: fit,
              alignment: alignment,
              frameBuilder: (context, image, frame, wasSynchronouslyLoaded) {
                if (wasSynchronouslyLoaded) return image;
                return AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOut,
                  child: image,
                );
              },
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.deepAubergine.withValues(alpha: 0.16),
                    AppColors.deepAubergine.withValues(
                      alpha: scrimOpacity * 0.42,
                    ),
                    AppColors.deepAubergine.withValues(alpha: scrimOpacity),
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
            ?child,
          ],
        ),
      ),
    );
  }
}
