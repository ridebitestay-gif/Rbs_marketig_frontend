import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rbs_callingsystem/app.dart';
import 'package:rbs_callingsystem/core/widgets/admin_shell.dart';

void main() {
  testWidgets(
    'Desktop login, Dashboard module boxes, category creation, and back-stack work cleanly',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const RbsSmartCallingApp());
      await tester.pumpAndSettle();

      expect(find.text('RBS Smart Calling'), findsOneWidget);
      expect(find.text('Sign In to Admin Panel'), findsOneWidget);

      await tester.tap(find.text('Sign In to Admin Panel'));
      await tester.pumpAndSettle();

      // Confirm NO Drawer exists and all modules show as Dashboard boxes
      expect(find.byType(Drawer), findsNothing);
      expect(find.text('All Control Center Modules'), findsOneWidget);
      expect(find.text('Categories'), findsOneWidget);
      expect(find.text('Campaign Management'), findsOneWidget);

      // Navigate into Categories via Dashboard box
      await tester.tap(find.text('Categories'));
      await tester.pumpAndSettle();
      expect(find.text('Category Management'), findsOneWidget);

      // Create Category
      await tester.tap(find.text('Add Category'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Category Name *'),
        'Pharmacies',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Description *'),
        'Medical stores and pharmacy chains',
      );
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      expect(find.text('Pharmacies'), findsOneWidget);

      // Tap Back button -> returns to Dashboard Overview
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Dashboard Overview'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Start screen Back button shows App Exit confirmation popup', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const RbsSmartCallingApp());
    await tester.pumpAndSettle();

    // Simulate Android system back press on initial start screen (Login)
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Exit RideBiteStay App?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Exit RideBiteStay App?'), findsNothing);

    // Sign in -> root Dashboard -> simulate system back press -> Exit popup appears
    await tester.tap(find.text('Sign In to Admin Panel'));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard Overview'), findsOneWidget);

    final dynamic popMessage = const JSONMethodCodec().encodeMethodCall(
      const MethodCall('popRoute'),
    );
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'flutter/navigation',
      popMessage,
      (_) {},
    );
    await tester.pumpAndSettle();
    expect(find.text('Exit RideBiteStay App?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Phone responsive layout opens every Dashboard module box and pops back without overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const RbsSmartCallingApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign In to Admin Panel'));
      await tester.pumpAndSettle();

      for (final item in kModuleBoxes) {
        final boxFinder = find.text(item.title).first;
        await tester.ensureVisible(boxFinder);
        await tester.pumpAndSettle();
        await tester.tap(boxFinder);
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'Overflow or error on ${item.route}',
        );

        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await tester.pumpAndSettle();
        expect(find.text('Dashboard Overview'), findsOneWidget);
      }

      // Also verify multi-step forward + step-by-step back stack:
      // Dashboard -> Campaign Management -> Details -> Full Call History -> Back -> Back -> Back
      final cmpBox = find.text('Campaign Management').first;
      await tester.ensureVisible(cmpBox);
      await tester.pumpAndSettle();
      await tester.tap(cmpBox);
      await tester.pumpAndSettle();

      final detailsBtn = find.text('Details').first;
      await tester.ensureVisible(detailsBtn);
      await tester.pumpAndSettle();
      await tester.tap(detailsBtn);
      await tester.pumpAndSettle();
      expect(find.text('Configuration & Compliance Summary'), findsOneWidget);

      final historyBtn = find.text('Full Call History');
      await tester.ensureVisible(historyBtn);
      await tester.pumpAndSettle();
      await tester.tap(historyBtn);
      await tester.pumpAndSettle();
      expect(find.text('Call History'), findsWidgets);

      // Step back 3 times cleanly
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Configuration & Compliance Summary'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Campaign Management'), findsWidgets);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Dashboard Overview'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
