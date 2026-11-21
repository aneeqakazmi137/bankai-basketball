import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/app/app.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';

void main() {
  testWidgets('BankaiApp launches and displays five-tab navigation shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: BankaiApp()));
    await tester.pumpAndSettle();

    // Verify app brand and initial Home placeholder content
    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text(AppStrings.homeWelcomePlaceholder), findsOneWidget);

    // Verify all 5 navigation destinations exist
    expect(find.text(AppStrings.navHome), findsOneWidget);
    expect(find.text(AppStrings.navTrain), findsOneWidget);
    expect(find.text(AppStrings.navChallenges), findsOneWidget);
    expect(find.text(AppStrings.navProgress), findsOneWidget);
    expect(find.text(AppStrings.navProfile), findsOneWidget);

    // Tap Train tab and verify navigation
    await tester.tap(find.text(AppStrings.navTrain));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.trainTitle), findsOneWidget);

    // Tap Challenges tab and verify navigation
    await tester.tap(find.text(AppStrings.navChallenges));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.challengesTitle), findsOneWidget);

    // Tap Progress tab and verify navigation
    await tester.tap(find.text(AppStrings.navProgress));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.progressTitle), findsOneWidget);

    // Tap Profile tab and verify navigation
    await tester.tap(find.text(AppStrings.navProfile));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.profileTitle), findsOneWidget);

    // Tap Home tab and return to Home
    await tester.tap(find.text(AppStrings.navHome));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.homeWelcomePlaceholder), findsOneWidget);
  });
}
