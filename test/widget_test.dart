import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rbs_callingsystem/app.dart';
import 'package:rbs_callingsystem/core/widgets/admin_shell.dart';

void main() {
  testWidgets('Desktop login, dashboard render, and category creation test', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const ProviderScope(child: RbsSmartCallingApp()));
    await tester.pumpAndSettle();

    expect(find.text('RBS Smart Calling'), findsOneWidget);
    expect(find.text('Sign In to Admin Panel'), findsOneWidget);

    await tester.tap(find.text('Sign In to Admin Panel'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Overview'), findsOneWidget);
    expect(find.text('Total Calls'), findsWidgets);
    expect(find.text('Interested Leads'), findsWidgets);

    // Navigate to Categories via Sidebar
    await tester.tap(find.text('Categories'));
    await tester.pumpAndSettle();
    expect(find.text('Category Management'), findsOneWidget);
    expect(find.text('Hospitals'), findsOneWidget);

    // Open Add Category dialog
    await tester.tap(find.text('Add Category'));
    await tester.pumpAndSettle();
    expect(find.text('Create New Category'), findsOneWidget);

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
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Phone responsive layout renders all sidebar routes without overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const ProviderScope(child: RbsSmartCallingApp()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sign In to Admin Panel'));
      await tester.pumpAndSettle();

      expect(find.text('Dashboard Overview'), findsOneWidget);

      // Visit every sidebar item on mobile 390x844 to guarantee zero overflow
      for (final item in kSidebarItems) {
        await tester.tap(find.byIcon(Icons.menu_rounded));
        await tester.pumpAndSettle();

        final navFinder = find.descendant(
          of: find.byType(Drawer),
          matching: find.text(item.label),
        );
        await tester.scrollUntilVisible(
          navFinder,
          120,
          scrollable: find
              .descendant(
                of: find.byType(Drawer),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.ensureVisible(navFinder);
        await tester.pumpAndSettle();
        await tester.tap(navFinder);
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'Failed on ${item.route}',
        );
      }

      // Also test IVR simulator button on phone
      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();
      final ivrFinder = find.descendant(
        of: find.byType(Drawer),
        matching: find.text('IVR Builder'),
      );
      await tester.scrollUntilVisible(
        ivrFinder,
        120,
        scrollable: find
            .descendant(
              of: find.byType(Drawer),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(ivrFinder);
      await tester.pumpAndSettle();
      await tester.tap(ivrFinder);
      await tester.pumpAndSettle();

      final simBtn = find.text('Simulate Press 1');
      await tester.ensureVisible(simBtn);
      await tester.pumpAndSettle();
      await tester.tap(simBtn);
      await tester.pumpAndSettle();
      expect(find.textContaining('Simulated DTMF "1"'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Sub-routes and interactive wizards render cleanly on phone', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const ProviderScope(child: RbsSmartCallingApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign In to Admin Panel'));
    await tester.pumpAndSettle();

    // Dashboard -> Import CSV -> Validation Preview
    await tester.tap(find.text('Import CSV'));
    await tester.pumpAndSettle();
    expect(find.text('CSV Upload Wizard'), findsOneWidget);

    await tester.tap(find.text('Go to Validation Preview'));
    await tester.pumpAndSettle();
    expect(find.text('CSV Preview & Validation'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Drawer -> Campaign Management -> Create Campaign Wizard & Campaign Details
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    final cmpFinder = find.descendant(
      of: find.byType(Drawer),
      matching: find.text('Campaign Management'),
    );
    await tester.ensureVisible(cmpFinder);
    await tester.tap(cmpFinder);
    await tester.pumpAndSettle();

    final detailsBtn = find.text('Details').first;
    await tester.ensureVisible(detailsBtn);
    await tester.pumpAndSettle();
    await tester.tap(detailsBtn);
    await tester.pumpAndSettle();
    expect(find.text('Configuration & Compliance Summary'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final allCampaignsBtn = find.text('All Campaigns');
    await tester.ensureVisible(allCampaignsBtn);
    await tester.pumpAndSettle();
    await tester.tap(allCampaignsBtn);
    await tester.pumpAndSettle();
    final createCampaignBtn = find.text('Create Campaign');
    await tester.ensureVisible(createCampaignBtn);
    await tester.pumpAndSettle();
    await tester.tap(createCampaignBtn);
    await tester.pumpAndSettle();
    expect(find.text('Create Calling Campaign'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Drawer -> Voice Library -> Audio Preview
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    final voiceFinder = find.descendant(
      of: find.byType(Drawer),
      matching: find.text('Voice Library'),
    );
    await tester.ensureVisible(voiceFinder);
    await tester.tap(voiceFinder);
    await tester.pumpAndSettle();
    final previewAudioBtn = find.text('Preview Audio').first;
    await tester.ensureVisible(previewAudioBtn);
    await tester.pumpAndSettle();
    await tester.tap(previewAudioBtn);
    await tester.pumpAndSettle();
    expect(find.text('Audio Recording Preview'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Drawer -> Staff & Roles -> Role & Permissions
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    final staffFinder = find.descendant(
      of: find.byType(Drawer),
      matching: find.text('Staff & Roles'),
    );
    await tester.scrollUntilVisible(
      staffFinder,
      120,
      scrollable: find
          .descendant(
            of: find.byType(Drawer),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(staffFinder);
    await tester.tap(staffFinder);
    await tester.pumpAndSettle();
    final rolePermBtn = find.text('Role & Permissions').first;
    await tester.ensureVisible(rolePermBtn);
    await tester.pumpAndSettle();
    await tester.tap(rolePermBtn);
    await tester.pumpAndSettle();
    expect(find.text('Role & Permissions Matrix (RBAC)'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
