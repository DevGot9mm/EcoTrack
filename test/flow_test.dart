import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ecotrack/main.dart';
import 'package:ecotrack/core/icons.dart';
import 'package:ecotrack/models/models.dart';
import 'package:ecotrack/screens/auth_screen.dart';
import 'package:ecotrack/screens/history_screen.dart';
import 'package:ecotrack/screens/add_activity_screen.dart';
import 'package:ecotrack/state/store.dart';
import 'package:ecotrack/core/theme.dart';
import 'package:ecotrack/widgets/celebrations.dart';
import 'package:ecotrack/widgets/common.dart';
import 'package:ecotrack/widgets/eco_dialog.dart';

void main() {
  testWidgets('welcome starts sign-up and hides skip on the last slide',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EcoTrackApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Skip'), findsNothing);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Join EcoTrack'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(3));

    await tester.tap(find.byType(EcoIconButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('I already have an account'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
  });

  testWidgets(
      'auth validation explains short passwords and accepts a one-character name',
      (WidgetTester tester) async {
    final EcoStore loginStore = EcoStore();
    addTearDown(loginStore.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: ecoTheme(),
        home: EcoScope(
          notifier: loginStore,
          child: const AuthScreen(),
        ),
      ),
    );
    expect(find.text('you@example.com'), findsOneWidget);
    await tester.tap(find.byType(TextField).first);
    await tester.pump();
    expect(find.text('you@example.com'), findsNothing);
    await tester.enterText(find.byType(TextField).at(0), 'person@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'short');
    await tester.tap(find.widgetWithText(EcoButton, 'Log in'));
    await tester.pumpAndSettle();
    expect(find.text('The password is incorrect.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    final EcoStore signupStore = EcoStore()..authMode = 'signup';
    addTearDown(signupStore.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: ecoTheme(),
        home: EcoScope(
          notifier: signupStore,
          child: const AuthScreen(),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField).at(0), '0');
    await tester.enterText(find.byType(TextField).at(1), 'person@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'password8');
    await tester.tap(find.text('Create my account'));
    await tester.pump(const Duration(seconds: 1));
    expect(signupStore.playerName, '0');
    expect(find.text('Would you like a quick tutorial?'), findsOneWidget);
    expect(find.byType(EcoDialog), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Google sign-in skips the tutorial while sign-up offers it',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final EcoStore loginStore = EcoStore()..authMode = 'login';
    addTearDown(loginStore.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: ecoTheme(),
        home: EcoScope(
          notifier: loginStore,
          child: const AuthScreen(),
        ),
      ),
    );
    await tester.ensureVisible(find.text('Continue with Google account'));
    await tester.tap(find.text('Continue with Google account'));
    await tester.pumpAndSettle();
    expect(loginStore.route, AppRoute.home);
    expect(find.text('Would you like a quick tutorial?'), findsNothing);

    final EcoStore signupStore = EcoStore()..authMode = 'signup';
    addTearDown(signupStore.dispose);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      MaterialApp(
        theme: ecoTheme(),
        home: EcoScope(
          notifier: signupStore,
          child: const AuthScreen(),
        ),
      ),
    );
    await tester.ensureVisible(find.text('Continue with Google account'));
    await tester.tap(find.text('Continue with Google account'));
    await tester.pumpAndSettle();
    expect(signupStore.route, AppRoute.home);
    expect(find.text('Would you like a quick tutorial?'), findsOneWidget);
    expect(find.byType(EcoDialog), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
  });

  testWidgets('guest tutorial walks through the tabs and starts an activity',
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
    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();
    expect(find.text('Would you like a quick tutorial?'), findsOneWidget);
    expect(find.byType(EcoDialog), findsOneWidget);
    await tester.tap(find.text('Show me around'));
    await tester.pumpAndSettle();

    final List<String> destinations = <String>[
      'Home',
      'History',
      'Stats',
      'Challenges',
      'Profile',
      'Home',
    ];
    for (int i = 0; i < destinations.length; i++) {
      expect(find.text('Step ${i + 1} of 7'), findsOneWidget);
      await tester.tap(find.text(destinations[i]).last);
      await tester.pumpAndSettle();
    }

    expect(find.text('Step 7 of 7'), findsOneWidget);
    await tester.tap(find.byType(EcoFab));
    await tester.pumpAndSettle();
    expect(find.text('Why not log your first activity?'), findsOneWidget);
    expect(find.byType(EcoDialog), findsOneWidget);
    final EcoStore store = EcoScope.of(
        tester.element(find.text('Why not log your first activity?')));
    expect(store.route, AppRoute.add);
    await tester.tap(find.text('Let’s get started'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 3'), findsOneWidget);
  });

  testWidgets('food logger lets people choose a cooking method',
      (WidgetTester tester) async {
    final EcoStore store = EcoStore();
    addTearDown(store.dispose);
    store.openAdd();

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: ecoTheme(),
        home: EcoScope(
          notifier: store,
          child: const AddActivityScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Food'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 4'), findsOneWidget);

    await tester.tap(find.text('Chicken & poultry'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Step 3 of 4'), findsOneWidget);
    expect(find.text('How was it cooked?'), findsOneWidget);

    final Finder fried = find.text('Chicken & poultry · fried');
    await tester.ensureVisible(fried);
    await tester.tap(fried);
    await tester.pumpAndSettle();
    expect(store.addKey, 'chicken_fried');
  });

  testWidgets('custom activity can be added from the final food choice',
      (WidgetTester tester) async {
    final EcoStore store = EcoStore();
    addTearDown(store.dispose);
    store.openAdd();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: ecoTheme(),
        home: EcoScope(
          notifier: store,
          child: const AddActivityScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Food'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Other meal or food'));
    await tester.tap(find.text('Other meal or food'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNWidgets(2));
    await tester.enterText(find.byType(TextField).at(0), '7');
    await tester.enterText(find.byType(TextField).at(1), 'words');
    await tester.tap(find.text('Use this estimate'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Use numbers only for total emissions, such as 2.5 kg CO₂e.',
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField).at(1), '2.37');
    await tester.tap(find.text('Use this estimate'));
    await tester.pumpAndSettle();

    expect(store.activityOf(store.addKey!)?.name, '7');
    expect(store.activityOf(store.addKey!)?.factor, 2.37);
    await tester.tap(find.text('Save activity'));
    await tester.pumpAndSettle();
    expect(store.lastActivity?.co2, 2.37);
  });

  testWidgets('shows the EcoTrack onboarding screen',
      (WidgetTester tester) async {
    // Disable infinite animations for testing
    debugDisableCelebrationAnimations = true;
    addTearDown(() => debugDisableCelebrationAnimations = false);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EcoTrackApp());
    await tester.pumpAndSettle();

    expect(find.text('Meet Eco'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));

    await _continueAsGuestWithoutTutorial(tester);

    expect(find.textContaining(', Guest'), findsOneWidget);

    expect(find.byTooltip('Profile'), findsNothing);
    expect(find.byTooltip('Eco tips'), findsNothing);
    await tester.tap(find.byIcon(Icons.tips_and_updates_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Eco Tips'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    final List<Finder> profileStatTiles = <Finder>[
      find.byType(StatTile).at(0),
      find.byType(StatTile).at(1),
      find.byType(StatTile).at(2),
    ];
    final double totalCardWidth = tester.getSize(profileStatTiles[0]).width;
    expect(tester.getSize(profileStatTiles[1]).width, totalCardWidth);
    expect(tester.getSize(profileStatTiles[2]).width, totalCardWidth);
    await tester.tap(find.text('badges'));
    await tester.pumpAndSettle();
    expect(find.text('Log your very first activity'), findsNothing);
    final Offset badgeCenter = tester.getCenter(find.text('First step'));
    final TestGesture mouse = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
    );
    await mouse.addPointer(location: badgeCenter);
    await mouse.moveTo(badgeCenter);
    await tester.pumpAndSettle();
    expect(find.text('Log your very first activity'), findsOneWidget);
    final List<Transform> badgeTransforms = tester
        .widgetList<Transform>(
          find.ancestor(
            of: find.text('Log your very first activity'),
            matching: find.byType(Transform),
          ),
        )
        .toList();
    expect(
      badgeTransforms.where(
          (Transform transform) => transform.transform.entry(0, 0) < -0.99),
      hasLength(2),
    );
    await mouse.removePointer();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.byType(MascotCrop).first);
    await tester.pumpAndSettle();
    expect(find.text('Choose a profile picture'), findsOneWidget);
    expect(find.byTooltip('Profile picture: Portrait 1. Tap to change.'),
        findsNothing);
    expect(find.byTooltip('Use Portrait 1 profile picture'), findsNothing);
    expect(find.byTooltip('Use Portrait 2 profile picture'), findsNothing);
    expect(find.byTooltip('Use Portrait 3 profile picture'), findsNothing);
    expect(find.bySemanticsLabel('Portrait 1 profile picture'), findsOneWidget);
    expect(
      find.descendant(
        of: find.bySemanticsLabel('Portrait 1 profile picture'),
        matching: find.byWidgetPredicate(
          (Widget widget) {
            if (widget is! Image || widget.image is! ResizeImage) return false;
            final ResizeImage image = widget.image as ResizeImage;
            return image.imageProvider is AssetImage &&
                (image.imageProvider as AssetImage).assetName ==
                    'assets/images/portraits/image.png' &&
                image.width! <= 256;
          },
        ),
      ),
      findsOneWidget,
    );

    await tester.tap(find.bySemanticsLabel('Portrait 2 profile picture'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Profile picture: Portrait 2. Tap to change.'),
        findsNothing);

    await tester.ensureVisible(find.text('Units & colors'));
    await tester.tap(find.text('Units & colors'));
    await tester.pumpAndSettle();
    expect(find.text('Carbon source colors'), findsOneWidget);
    await tester.tap(find.text('Miles'));
    await tester.pumpAndSettle();
    expect(find.text('mi'), findsOneWidget);
    await tester.tap(find.text('Units & colors'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('#8E44AD').first);
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget is Semantics &&
            widget.properties.label == 'Transport color #8E44AD' &&
            widget.properties.selected == true,
      ),
      findsOneWidget,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Tips').last);
    await tester.tap(find.text('Tips').last);
    await tester.pumpAndSettle();
    expect(find.text('Eco Tips'), findsOneWidget);

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Account & security'));
    await tester.tap(find.text('Account & security'));
    await tester.pumpAndSettle();
    expect(find.text('Account & security'), findsWidgets);
    expect(find.text('Save name'), findsOneWidget);
    await tester.tap(find.text('Save name'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Help & support'));
    await tester.tap(find.text('Help & support'));
    await tester.pumpAndSettle();
    expect(find.text('Where is my data stored?'), findsOneWidget);
    await tester.ensureVisible(find.text('Browse Eco Tips'));
    await tester.tap(find.text('Browse Eco Tips'));
    await tester.pumpAndSettle();
    expect(find.text('Eco Tips'), findsOneWidget);

    await tester.tap(find.text('History').last);
    await tester.pumpAndSettle();
    expect(find.text('History'), findsWidgets);

    await tester.tap(find.text('Stats').last);
    await tester.pumpAndSettle();
    expect(find.text('Statistics'), findsOneWidget);
    expect(find.text('Below 42.0 kg/week'), findsOneWidget);
    expect(find.text('Below 6.0 kg CO₂e/day'), findsOneWidget);

    await tester.tap(find.text('Challenges').last);
    await tester.pumpAndSettle();
    expect(find.text('Challenges'), findsWidgets);
    await tester.tap(find.widgetWithText(EcoButton, 'Check in today').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('daily check-ins'), findsOneWidget);
    expect(
      find.text('Checked in today').evaluate().isNotEmpty ||
          find.textContaining('Claim ').evaluate().isNotEmpty,
      isTrue,
    );

    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Log activity').first);
    await tester.tap(find.text('Log activity').first);
    await tester.pumpAndSettle();
    expect(find.text('What did you do?'), findsOneWidget);

    await tester.tap(find.text('Transport'));
    await tester.pumpAndSettle();
    final Finder transportCard = find
        .ancestor(
          of: find.text('Transport').first,
          matching: find.byType(EcoCard),
        )
        .first;
    expect(tester.widget<EcoCard>(transportCard).highlighted, isTrue);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Pick the activity'), findsOneWidget);
    final Finder carCard = find
        .ancestor(
          of: find.text('Car'),
          matching: find.byType(EcoCard),
        )
        .first;
    final Finder motorcycleCard = find
        .ancestor(
          of: find.text('Motorcycle'),
          matching: find.byType(EcoCard),
        )
        .first;
    expect(tester.getSize(carCard).width, greaterThan(150));
    expect(
      tester.getSize(motorcycleCard).width,
      tester.getSize(carCard).width,
    );
    final Finder busCard = find
        .ancestor(
          of: find.text('Bus'),
          matching: find.byType(EcoCard),
        )
        .first;
    expect(tester.widget<EcoCard>(busCard).onTap, isNotNull);
    expect(
      find.descendant(of: busCard, matching: find.byType(Pressable)),
      findsOneWidget,
    );
    await tester.ensureVisible(busCard);
    await tester.tap(busCard);
    await tester.pumpAndSettle();
    expect(tester.widget<EcoCard>(busCard).highlighted, isTrue);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('How much?'), findsOneWidget);
    expect(find.text('Bus'), findsOneWidget);
    expect(find.text('mi'), findsOneWidget);

    await tester.tap(find.text('Save activity'));
    await tester.pumpAndSettle();
    expect(find.text('Nice work'), findsOneWidget);

    await tester.tap(find.text('Back to home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Instagram'));
    expect(find.text('Follow EcoTrack'), findsOneWidget);
    expect(find.text('TikTok'), findsOneWidget);
    expect(find.text('X'), findsOneWidget);
    expect(find.text('YouTube'), findsNothing);
    await tester.ensureVisible(find.text('Log out'));
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Log out?'), findsOneWidget);
    expect(find.byType(EcoDialog), findsOneWidget);
    await tester.tap(find.text('Log out').last);
    await tester.pumpAndSettle();
    expect(find.text('Meet Eco'), findsOneWidget);
  });

  testWidgets('saved tips filter shows bookmarked tips only',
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

    await tester.tap(find.byIcon(Icons.tips_and_updates_outlined));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Saved'));
    expect(
      tester.getTopLeft(find.text('Saved')).dx,
      greaterThan(tester.getTopRight(find.text('All')).dx),
    );
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('No saved tips yet'), findsOneWidget);

    await tester.ensureVisible(find.text('All'));
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    final Finder bookmarkButtons = find.byWidgetPredicate(
      (Widget widget) => widget is EcoIconButton && widget.icon == 'bookmark',
    );
    await tester.ensureVisible(bookmarkButtons.first);
    await tester.tap(bookmarkButtons.first);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await tester.ensureVisible(find.text('Saved'));
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();

    expect(find.text('No saved tips yet'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget is EcoIconButton && widget.icon == 'bookmarkOn',
      ),
      findsOneWidget,
    );
    final Finder savedTip = find
        .ancestor(
          of: find.text('Walk trips under 2 km'),
          matching: find.byType(EcoCard),
        )
        .first;
    expect(
      find.descendant(
        of: savedTip,
        matching: find.byWidgetPredicate(
          (Widget widget) => widget is EcoIcon && widget.name == 'bookmark',
        ),
      ),
      findsNothing,
    );
  });

  testWidgets('history rows open the same details on tap and long press',
      (WidgetTester tester) async {
    final EcoStore store = EcoStore();
    addTearDown(store.dispose);
    final Entry entry = store.sortedActivities.first;
    final String activityName = store.activityOf(entry.key)!.name;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: ecoTheme(),
        home: EcoScope(
          notifier: store,
          child: const Scaffold(body: HistoryScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final Finder row = find.text(activityName).first;
    await tester.ensureVisible(row);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.text('Delete this entry'), findsOneWidget);

    Navigator.of(tester.element(find.text('Delete this entry'))).pop();
    await tester.pumpAndSettle();
    await tester.ensureVisible(row);
    await tester.longPress(row);
    await tester.pumpAndSettle();
    expect(find.text('Delete this entry'), findsOneWidget);
    await tester.tap(find.text('Delete this entry'));
    await tester.pumpAndSettle();
    expect(store.activities.any((Entry item) => item.id == entry.id), isFalse);
    await tester.pump(const Duration(seconds: 3));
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
