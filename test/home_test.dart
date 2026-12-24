import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ecotrack/main.dart';
import 'package:ecotrack/core/icons.dart';
import 'package:ecotrack/models/models.dart';
import 'package:ecotrack/screens/challenges_screen.dart';
import 'package:ecotrack/screens/home_screen.dart';
import 'package:ecotrack/state/store.dart';
import 'package:ecotrack/core/theme.dart';
import 'package:ecotrack/widgets/celebrations.dart';
import 'package:ecotrack/widgets/common.dart';

void main() {
  testWidgets('challenge cards reflect daily check-in state',
      (WidgetTester tester) async {
    final EcoStore store = EcoStore();
    addTearDown(store.dispose);
    final Challenge multiDay = store.challenges.firstWhere(
      (Challenge challenge) => challenge.target >= 3 && !challenge.featured,
    );
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: ecoTheme(),
        home: EcoScope(
          notifier: store,
          child: const ChallengesScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text(multiDay.title),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(multiDay.title), findsOneWidget);
    expect(find.text('0 / ${multiDay.target.round()}'), findsOneWidget);

    final Finder card = find
        .ancestor(
          of: find.text(multiDay.title),
          matching: find.byType(Pressable),
        )
        .first;
    final Finder checkIn = find.descendant(
      of: card,
      matching: find.widgetWithText(EcoButton, 'Check in today'),
    );
    await tester.scrollUntilVisible(
      checkIn,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(ListView), const Offset(0, -240));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(checkIn);
    await tester.pump();
    expect(
        find.descendant(
          of: card,
          matching: find.widgetWithText(EcoButton, 'Checked in today'),
        ),
        findsOneWidget);
    expect(multiDay.progress, 1);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('today challenge can be claimed after its final check-in',
      (WidgetTester tester) async {
    final EcoStore store = EcoStore();
    addTearDown(store.dispose);
    final Challenge featured = store.challenges.firstWhere(
      (Challenge challenge) => challenge.featured,
    );
    final DateTime today = DateTime.now();
    final int target = featured.target.round();
    for (int i = 0; i < target; i++) {
      store.challengeDone(
        featured.id,
        now: DateTime(today.year, today.month, today.day)
            .subtract(Duration(days: target - i - 1)),
      );
    }

    expect(featured.state, ChallengeState.claimable);
    expect(store.challengeCheckedInToday(featured.id), isTrue);
    await tester.pump(const Duration(seconds: 3));
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: ecoTheme(),
        home: EcoScope(notifier: store, child: const HomeScreen()),
      ),
    );
    await tester.pump();

    final Finder claimButton =
        find.widgetWithText(EcoButton, 'Claim ${featured.reward} pts');
    await tester.ensureVisible(claimButton);
    await tester.tap(claimButton);
    await tester.pump();

    expect(featured.state, ChallengeState.claimed);
  });

  testWidgets('featured challenge on challenges screen can be claimed',
      (WidgetTester tester) async {
    debugDisableCelebrationAnimations = true;
    addTearDown(() => debugDisableCelebrationAnimations = false);
    final EcoStore store = EcoStore();
    addTearDown(store.dispose);
    final Challenge featured = store.challenges.firstWhere(
      (Challenge challenge) => challenge.featured,
    );
    final DateTime today = DateTime.now();
    final int target = featured.target.round();
    for (int i = 0; i < target; i++) {
      store.challengeDone(
        featured.id,
        now: DateTime(today.year, today.month, today.day)
            .subtract(Duration(days: target - i - 1)),
      );
    }

    await tester.pump(const Duration(seconds: 3));
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: ecoTheme(),
        home: EcoScope(notifier: store, child: const ChallengesScreen()),
      ),
    );
    await tester.pump();

    final Finder claimButton =
        find.widgetWithText(EcoButton, 'Claim ${featured.reward} pts');
    await tester.tap(claimButton);
    await tester.pump();

    expect(featured.state, ChallengeState.claimed);
  });

  testWidgets('home banners keep their content without action buttons',
      (WidgetTester tester) async {
    final EcoStore store = EcoStore()..playerAvatar = 'face-happy';
    addTearDown(store.dispose);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: ecoTheme(),
        home: EcoScope(
          notifier: store,
          child: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('TODAY SO FAR'), findsOneWidget);
    expect(find.byType(PageView), findsOneWidget);
    expect(tester.getSize(find.byType(PageView)).height, 214);
    expect(find.text('Log activity'), findsNothing);
    final Finder todayCard =
        find.byKey(const ValueKey<String>('home-banner-today-card'));
    expect(
      find.descendant(
        of: todayCard,
        matching: find.textContaining('Below '),
      ),
      findsOneWidget,
    );
    expect(find.text('Below 42.0 kg/week'), findsOneWidget);

    final Offset bannerCenter = tester.getCenter(find.text('TODAY SO FAR'));
    await tester.dragFrom(
      bannerCenter,
      const Offset(-300, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(find.text('A QUICK WIN'), findsOneWidget);
    expect(
      find.text(
        'Find easy ideas for lighter trips, meals, and home energy on our Tips page.',
      ),
      findsOneWidget,
    );
    expect(find.text('Explore Eco Tips'), findsNothing);

    final Offset carouselCenter = tester.getCenter(find.byType(PageView));
    await tester.sendEventToBinding(
      PointerScrollEvent(
        position: carouselCenter,
        scrollDelta: const Offset(0, 80),
        kind: PointerDeviceKind.mouse,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('KEEP YOUR MOMENTUM'), findsOneWidget);
    expect(find.text('View challenges'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (Widget widget) => widget is EcoIcon && widget.name == 'flag',
      ),
      findsOneWidget,
    );
  });

  testWidgets('dark mode switches app surfaces and keeps readable text',
      (WidgetTester tester) async {
    debugDisableCelebrationAnimations = true;
    addTearDown(() => debugDisableCelebrationAnimations = false);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EcoTrackApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await _continueAsGuestWithoutTutorial(tester);
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();

    expect(find.byTooltip('Switch to dark appearance'), findsNothing);
    expect(find.byTooltip('Switch to light appearance'), findsNothing);
    await tester.tap(find.byType(FlipIconButton));
    await tester.pumpAndSettle();

    final ThemeData darkTheme =
        tester.widget<MaterialApp>(find.byType(MaterialApp)).theme!;
    expect(darkTheme.brightness, Brightness.dark);
    expect(darkTheme.colorScheme.surface, EcoDark.surface);
    expect(darkTheme.colorScheme.onSurface, EcoDark.ink);
    expect(darkTheme.scaffoldBackgroundColor, EcoDark.ground);
    final DefaultTextStyle profileHeadingStyle =
        tester.widget<DefaultTextStyle>(
      find
          .ancestor(
            of: find.text('Carbon limits'),
            matching: find.byType(DefaultTextStyle),
          )
          .first,
    );
    expect(profileHeadingStyle.style.color, EcoDark.ink);

    await tester.tap(find.byType(FlipIconButton));
    await tester.pumpAndSettle();

    final ThemeData lightTheme =
        tester.widget<MaterialApp>(find.byType(MaterialApp)).theme!;
    expect(lightTheme.brightness, Brightness.light);
  });

  testWidgets('home challenge changes to claim and completed states',
      (WidgetTester tester) async {
    debugDisableCelebrationAnimations = true;
    addTearDown(() => debugDisableCelebrationAnimations = false);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EcoTrackApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await _continueAsGuestWithoutTutorial(tester);

    await tester.ensureVisible(find.text('I did this today'));
    await tester.tap(find.text('I did this today'));
    await tester.pump(const Duration(seconds: 3));
    expect(
      find.text('Checked in today').evaluate().isNotEmpty ||
          find.textContaining('Claim ').evaluate().isNotEmpty,
      isTrue,
    );
  });

  testWidgets('home small-win cards all match walk and AC card size',
      (WidgetTester tester) async {
    debugDisableCelebrationAnimations = true;
    addTearDown(() => debugDisableCelebrationAnimations = false);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EcoTrackApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await _continueAsGuestWithoutTutorial(tester);
    await tester.ensureVisible(find.text('Small wins for today'));

    const List<String> tipTitles = <String>[
      'Walk trips under 2 km',
      'Set the AC to 25°C',
      'Swap one beef meal a week',
      'Unplug chargers when idle',
    ];
    final List<Size> cardSizes = tipTitles.map((String title) {
      final Finder card = find.ancestor(
        of: find.text(title),
        matching: find.byType(EcoCard),
      );
      return tester.getSize(card);
    }).toList();

    expect(cardSizes, hasLength(4));
    expect(cardSizes, everyElement(const Size(214, 142)));
  });
}

Future<void> _continueAsGuestWithoutTutorial(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Continue as guest'));
  await tester.tap(find.text('Continue as guest'));
  await tester.pumpAndSettle();
  if (find.text('Would you like a quick tutorial?').evaluate().isNotEmpty) {
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
  }
}
