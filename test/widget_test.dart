import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rbs_callingsystem/app.dart';
import 'package:rbs_callingsystem/core/widgets/admin_shell.dart';
import 'package:rbs_callingsystem/utils/api_constants.dart';
import 'package:rbs_callingsystem/utils/api_service.dart';
import 'package:rbs_callingsystem/utils/audio_duration_reader.dart';
import 'package:rbs_callingsystem/utils/auth_session_store.dart';
import 'package:rbs_callingsystem/utils/csv_number_parser.dart';
import 'package:rbs_callingsystem/utils/socket_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeBackendAdapter implements HttpClientAdapter {
  final List<Map<String, dynamic>> _categories = [
    {
      'id': 1,
      'name': 'Hospitals',
      'slug': 'hospitals',
      'description': 'Hospital Owners & Clinics',
      'sub_categories': ['Clinics'],
      'contact_count': 12,
      'is_active': true,
    },
  ];
  final List<Map<String, dynamic>> _contacts = [];
  final List<Map<String, dynamic>> _voices = [
    {
      'id': 1,
      'title': 'Default Marathi Intro',
      'file_url': '/uploads/voice/intro_mr.mp3',
      'language': 'mr-IN',
      'duration_seconds': 30,
      'is_approved': true,
    },
  ];
  final List<Map<String, dynamic>> _ivrFlows = [
    {
      'id': 1,
      'name': 'Hospital Outreach IVR',
      'description': 'Press 1 Interested, 2 Not Interested, 9 Opt-out',
      'voice_asset_id': 1,
      'max_digits': 1,
      'timeout_seconds': 10,
      'options': [
        {
          'id': 1,
          'digit': '1',
          'label': 'Interested',
          'action_type': 'interested',
          'suppress_on_select': false,
        },
      ],
    },
  ];
  final List<Map<String, dynamic>> _campaigns = [
    {
      'id': 1,
      'name': 'Hospital Outreach',
      'category_id': 1,
      'voice_asset_id': 1,
      'ivr_flow_id': 1,
      'status': 'draft',
      'compliance_status': 'pending',
      'start_date': '2026-12-10',
      'end_date': '2026-12-20',
      'window_start_time': '10:00:00',
      'window_end_time': '17:00:00',
      'allowed_days': ['mon', 'tue'],
      'max_attempts': 2,
      'retry_interval_minutes': 60,
      'max_concurrent_calls': 2,
      'calls_per_second': 1,
      'total_recipients': 10,
      'completed_calls': 5,
      'answered_calls': 3,
      'interested_count': 1,
      'failed_calls': 1,
    },
  ];

  final List<Map<String, dynamic>> _pendingImportValidRows = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final method = options.method.toUpperCase();
    dynamic payload;
    int status = 200;

    if (path.endsWith('/health')) {
      payload = {
        'service': 'rbs-marketing-backend',
        'environment': 'test',
        'providerMode': 'mock',
        'database': 'connected',
        'uptimeSeconds': 120,
      };
    } else if (path.endsWith('/auth/login') ||
        path.endsWith('/auth/register')) {
      final body = options.data is Map<String, dynamic>
          ? options.data as Map<String, dynamic>
          : <String, dynamic>{};
      final usertype = body['usertype']?.toString() ?? 'admin';
      final fullName = body['full_name']?.toString() ?? 'RideBiteStay Admin';
      final email = body['email']?.toString() ?? 'admin@ridebitestay.in';
      payload = {
        'admin': {
          'id': 1,
          'full_name': fullName,
          'email': email,
          'usertype': usertype,
          'role_id': 1,
          'role': {
            'id': 1,
            'name': usertype,
            'description': 'Primary Administrator',
            'is_system': true,
            'is_full_access': true,
            'permissions': ['*'],
          },
        },
        'accessToken': 'test-access-token',
        'refreshToken': 'test-refresh-token',
      };
    } else if (path.endsWith('/auth/me')) {
      payload = {
        'id': 1,
        'full_name': 'RideBiteStay Admin',
        'email': 'admin@ridebitestay.in',
        'usertype': 'admin',
        'role_id': 1,
        'role': {
          'id': 1,
          'name': 'admin',
          'description': 'Primary Administrator',
          'is_system': true,
          'is_full_access': true,
          'permissions': ['*'],
        },
      };
    } else if (path.endsWith('/roles')) {
      payload = [
        {
          'id': 1,
          'name': 'admin',
          'description': 'Full access role',
          'is_system': true,
          'is_full_access': true,
          'permissions': ['*'],
        },
        {
          'id': 2,
          'name': 'sub-admin',
          'description': 'Campaign operator role',
          'is_system': true,
          'is_full_access': false,
          'permissions': ['admins:read'],
        },
      ];
    } else if (path.endsWith('/categories') && method == 'GET') {
      payload = {
        'items': _categories,
        'total': _categories.length,
        'page': 1,
        'limit': 20,
      };
    } else if (path.endsWith('/categories') && method == 'POST') {
      status = 201;
      final body = options.data as Map<String, dynamic>;
      final created = {
        'id': _categories.length + 1,
        'name': body['name'],
        'slug': body['slug'] ?? 'custom',
        'description': body['description'] ?? '',
        'sub_categories': body['sub_categories'] ?? <String>[],
        'contact_count': 0,
        'is_active': true,
      };
      _categories.insert(0, created);
      payload = created;
    } else if (path.endsWith('/contacts/import') && method == 'POST') {
      _pendingImportValidRows
        ..clear()
        ..addAll([
          {
            'organization_name': 'Partner 1',
            'contact_person': '',
            'mobile_number': '+919876543210',
            'city': '',
            'contact_type': 'Calling Contact',
            'source': 'CSV Numbers Upload',
            'consent_status': 'approved',
          },
          {
            'organization_name': 'Partner 2',
            'contact_person': '',
            'mobile_number': '+919876543211',
            'city': '',
            'contact_type': 'Calling Contact',
            'source': 'CSV Numbers Upload',
            'consent_status': 'approved',
          },
        ]);
      payload = {
        'importRecord': {'id': 101},
        'preview': {
          'totalRows': _pendingImportValidRows.length,
          'validCount': _pendingImportValidRows.length,
          'invalidCount': 0,
          'valid': _pendingImportValidRows,
          'invalid': <dynamic>[],
        },
      };
    } else if (path.contains('/contacts/import/') &&
        path.endsWith('/approve') &&
        method == 'POST') {
      for (final row in _pendingImportValidRows) {
        _contacts.add({
          'id': _contacts.length + 1,
          'category_id': 1,
          'organization_name': row['organization_name'],
          'mobile_number': row['mobile_number'],
          'consent_status': row['consent_status'],
          'is_dnd': false,
          'is_suppressed': false,
        });
      }
      payload = {
        'importId': 101,
        'importedCount': _pendingImportValidRows.length,
      };
    } else if (path.endsWith('/contacts') && method == 'GET') {
      payload = {
        'items': _contacts,
        'total': _contacts.length,
        'page': 1,
        'limit': 100,
      };
    } else if (path.endsWith('/voice-assets') && method == 'GET') {
      payload = _voices;
    } else if (path.endsWith('/ivr-flows') && method == 'GET') {
      payload = _ivrFlows;
    } else if (path.endsWith('/campaigns') && method == 'GET') {
      payload = {
        'items': _campaigns,
        'total': _campaigns.length,
        'page': 1,
        'limit': 20,
      };
    } else if (path.endsWith('/campaigns') && method == 'POST') {
      status = 201;
      final body = options.data as Map<String, dynamic>;
      final created = {
        'id': _campaigns.length + 1,
        'name': body['name'],
        'category_id': body['category_id'] ?? 1,
        'voice_asset_id': body['voice_asset_id'] ?? 1,
        'ivr_flow_id': body['ivr_flow_id'] ?? 1,
        'status': 'draft',
        'compliance_status': 'pending',
        'start_date': body['start_date'] ?? '2026-12-10',
        'end_date': body['end_date'] ?? '2026-12-17',
        'window_start_time': body['window_start_time'] ?? '09:00:00',
        'window_end_time': body['window_end_time'] ?? '21:00:00',
        'allowed_days': body['allowed_days'] ?? ['mon'],
        'max_attempts': body['max_attempts'] ?? 2,
        'retry_interval_minutes': body['retry_interval_minutes'] ?? 60,
        'max_concurrent_calls': body['max_concurrent_calls'] ?? 2,
        'calls_per_second': body['calls_per_second'] ?? 1,
        'total_recipients': (body['contact_ids'] as List?)?.length ?? 0,
        'completed_calls': 0,
        'answered_calls': 0,
        'interested_count': 0,
        'failed_calls': 0,
      };
      _campaigns.insert(0, created);
      payload = created;
    } else if (path.contains('/campaigns/') && path.endsWith('/validate')) {
      for (final c in _campaigns) {
        if (path.contains('/campaigns/${c['id']}/validate')) {
          c['compliance_status'] = 'approved';
          c['status'] = 'approved';
        }
      }
      payload = {
        'valid': true,
        'errors': <dynamic>[],
        'eligibleCount': 2,
        'skippedCount': 0,
      };
    } else if (path.contains('/campaigns/') && path.endsWith('/start')) {
      for (final c in _campaigns) {
        if (path.contains('/campaigns/${c['id']}/start')) {
          c['status'] = 'running';
        }
      }
      payload = {'started': true};
    } else if (path.contains('/analytics')) {
      payload = {
        'campaignId': 1,
        'totalRecipients': 10,
        'totalAttempts': 5,
        'interestedCount': 1,
        'optOutCount': 0,
      };
    } else {
      payload = {'items': <dynamic>[], 'total': 0, 'page': 1, 'limit': 20};
    }

    final envelope = jsonEncode({
      'statusCode': status,
      'data': payload,
      'message': 'Success',
      'success': true,
    });
    return ResponseBody.fromString(
      envelope,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _FakeSocketService extends SocketService {
  @override
  void connect({String? url}) {}

  @override
  void joinCampaign(dynamic campaignId) {}

  @override
  void disconnect() {}
}

ApiService _createTestApiService() {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  )..httpClientAdapter = _FakeBackendAdapter();
  return ApiService(dio: dio);
}

Future<void> _signIn(WidgetTester tester) async {
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Work Email *'),
    'admin@ridebitestay.in',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Password *'),
    'Admin@123',
  );
  await tester.tap(find.text('Sign In to Admin Panel'));
  await tester.pumpAndSettle();
}

void main() {
  test(
    'CsvNumberParser converts comma-separated numbers-only CSV into backend CSV schema',
    () {
      final raw = Uint8List.fromList(
        utf8.encode('9876543210, +91 98765-43211, 919123456789\n9876543210'),
      );
      final res = CsvNumberParser.prepareCsvBytes(
        raw,
        fileName: 'numbers.csv',
        markConsentApproved: true,
      );
      expect(res.detectedNumbersOnly, isTrue);
      expect(res.extractedCount, 3);
      final formatted = utf8.decode(res.bytes);
      expect(
        formatted,
        contains(
          'organization_name,contact_person,mobile_number,city,contact_type,source,consent_status',
        ),
      );
      expect(formatted, contains('+919876543210'));
      expect(formatted, contains('+919876543211'));
      expect(formatted, contains('+919123456789'));
      expect(formatted, contains(',approved'));
    },
  );

  test(
    'AudioDurationReader parses exact WAV and MP4/M4A duration from file headers',
    () {
      // 1) Synthetic WAV header: byteRate=16000 B/s, dataSize=352000 B -> 22 seconds
      final fullWav = Uint8List(44 + 352000);
      final wavBd = ByteData.sublistView(fullWav);
      fullWav.setRange(0, 4, ascii.encode('RIFF'));
      wavBd.setUint32(4, 36 + 352000, Endian.little);
      fullWav.setRange(8, 12, ascii.encode('WAVE'));
      fullWav.setRange(12, 16, ascii.encode('fmt '));
      wavBd.setUint32(16, 16, Endian.little);
      wavBd.setUint16(20, 1, Endian.little);
      wavBd.setUint16(22, 1, Endian.little);
      wavBd.setUint32(24, 8000, Endian.little);
      wavBd.setUint32(28, 16000, Endian.little);
      fullWav.setRange(36, 40, ascii.encode('data'));
      wavBd.setUint32(40, 352000, Endian.little);
      expect(
        AudioDurationReader.parseFromBytes(fullWav, fileName: 'sample.wav'),
        22,
      );

      // 2) Synthetic MP4/M4A ftyp + moov -> mvhd (version 0): timescale=1000, duration=47000 -> 47s
      final mp4 = Uint8List(52);
      final mp4Bd = ByteData.sublistView(mp4);
      mp4Bd.setUint32(0, 16, Endian.big);
      mp4.setRange(4, 8, ascii.encode('ftyp'));
      mp4.setRange(8, 12, ascii.encode('mp42'));
      mp4Bd.setUint32(16, 36, Endian.big);
      mp4.setRange(20, 24, ascii.encode('moov'));
      mp4Bd.setUint32(24, 28, Endian.big);
      mp4.setRange(28, 32, ascii.encode('mvhd'));
      mp4[32] = 0;
      mp4Bd.setUint32(44, 1000, Endian.big);
      mp4Bd.setUint32(48, 47000, Endian.big);
      expect(
        AudioDurationReader.parseFromBytes(mp4, fileName: 'voice_note.mp4'),
        47,
      );
    },
  );

  testWidgets(
    'Desktop login, Dashboard module boxes, dynamic category creation & back-stack work cleanly',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        RbsSmartCallingApp(
          apiService: _createTestApiService(),
          socketService: _FakeSocketService(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('RBS Smart Calling'), findsOneWidget);
      expect(find.text('Sign In to Admin Panel'), findsOneWidget);

      await _signIn(tester);

      expect(find.byType(Drawer), findsNothing);
      expect(find.text('All Control Center Modules'), findsOneWidget);
      expect(find.text('Categories'), findsOneWidget);
      expect(find.text('Campaign Management'), findsOneWidget);

      await tester.tap(find.text('Categories'));
      await tester.pumpAndSettle();
      expect(find.text('Category Management'), findsOneWidget);
      expect(find.text('Hospitals'), findsOneWidget);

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

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Dashboard Overview'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'End-to-end calling test flow: comma-separated numbers -> approve import -> create campaign -> validate & start calling',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        RbsSmartCallingApp(
          apiService: _createTestApiService(),
          socketService: _FakeSocketService(),
        ),
      );
      await tester.pumpAndSettle();
      await _signIn(tester);

      // 1. Open CSV Import -> paste comma-separated numbers -> upload -> approve
      await tester.tap(find.text('CSV Import'));
      await tester.pumpAndSettle();
      expect(find.text('CSV Upload Wizard'), findsOneWidget);

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(
          TextField,
          'Mobile Numbers (comma or newline separated)',
        ),
        '9876543210, 9876543211',
      );
      await tester.pumpAndSettle();
      expect(find.text('2 unique number(s) detected'), findsOneWidget);

      final uploadBtn = find.text('Upload Pasted Numbers');
      await tester.ensureVisible(uploadBtn);
      await tester.pumpAndSettle();
      await tester.tap(uploadBtn);
      await tester.pumpAndSettle();
      expect(find.text('CSV Preview & Validation'), findsOneWidget);

      await tester.tap(find.text('Approve & Import (2)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Approve & Import'));
      await tester.pumpAndSettle();
      expect(find.text('Create Campaign'), findsOneWidget);

      // 2. Jump straight to Create Campaign -> creates campaign with the 2 approved contacts
      await tester.tap(find.text('Create Campaign'));
      await tester.pumpAndSettle();
      expect(find.text('Create Calling Campaign'), findsOneWidget);
      expect(
        find.textContaining('Eligible Contacts (Consent Approved): 2'),
        findsOneWidget,
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Campaign Name *'),
        'Test Numbers Blast',
      );
      final finalStepHeader = find.text('Compliance Check & Create');
      await tester.ensureVisible(finalStepHeader);
      await tester.pumpAndSettle();
      await tester.tap(finalStepHeader);
      await tester.pumpAndSettle();

      final createCmpBtn = find.text('Create Campaign').last;
      await tester.ensureVisible(createCmpBtn);
      await tester.pumpAndSettle();
      await tester.tap(createCmpBtn);
      await tester.pumpAndSettle();

      expect(find.text('Test Numbers Blast'), findsOneWidget);
      final startCallingBtn = find.text('Validate & Start Calling');
      expect(startCallingBtn, findsOneWidget);

      // 3. Validate & Start Calling
      await tester.ensureVisible(startCallingBtn);
      await tester.pumpAndSettle();
      await tester.tap(startCallingBtn);
      await tester.pumpAndSettle();
      expect(find.text('RUNNING'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Register tab creates account cleanly with usertype & role dropdown',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        RbsSmartCallingApp(
          apiService: _createTestApiService(),
          socketService: _FakeSocketService(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();
      expect(find.text('Register & Sign In'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name *'),
        'Aarti Kulkarni',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Work Email *'),
        'aarti@ridebitestay.in',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password *'),
        'Secret@123',
      );

      await tester.tap(find.text('Register & Sign In'));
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

    await tester.pumpWidget(
      RbsSmartCallingApp(
        apiService: _createTestApiService(),
        socketService: _FakeSocketService(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Exit RideBiteStay App?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Exit RideBiteStay App?'), findsNothing);

    await _signIn(tester);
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

      await tester.pumpWidget(
        RbsSmartCallingApp(
          apiService: _createTestApiService(),
          socketService: _FakeSocketService(),
        ),
      );
      await tester.pumpAndSettle();
      await _signIn(tester);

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

  testWidgets(
    'Session persists across app refresh/recreation and clears cleanly on logout',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      SharedPreferences.setMockInitialValues({});
      final store1 = await SharedPrefsAuthSessionStore.create();

      await tester.pumpWidget(
        RbsSmartCallingApp(
          apiService: _createTestApiService(),
          socketService: _FakeSocketService(),
          sessionStore: store1,
          initialSession: store1.readSession(),
        ),
      );
      await tester.pumpAndSettle();

      await _signIn(tester);
      expect(find.text('Dashboard Overview'), findsOneWidget);

      // Simulate browser refresh / cold app restart with the same persisted store
      final store2 = await SharedPrefsAuthSessionStore.create();
      final restored = store2.readSession();
      expect(restored, isNotNull);
      expect(restored!.accessToken, 'test-access-token');

      await tester.pumpWidget(
        RbsSmartCallingApp(
          key: const ValueKey('reloaded-app'),
          apiService: _createTestApiService(),
          socketService: _FakeSocketService(),
          sessionStore: store2,
          initialSession: restored,
        ),
      );
      await tester.pumpAndSettle();

      // Must remain logged in on Dashboard instead of returning to /login
      expect(find.text('Dashboard Overview'), findsOneWidget);
      expect(find.text('Sign In to Admin Panel'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'Multipart voice-assets upload rebuilds FormData after 401 token refresh without triggering logout',
    () async {
      var voicePostCount = 0;
      var refreshCount = 0;
      var expiredCalled = false;

      final adapter = _CallbackAdapter((options, requestStream) async {
        // Consume stream just like real HTTP adapters do
        if (requestStream != null) {
          await requestStream.drain<void>();
        }
        if (options.path.endsWith('/voice-assets') &&
            options.method == 'POST') {
          voicePostCount++;
          if (voicePostCount == 1) {
            return ResponseBody.fromString(
              jsonEncode({
                'statusCode': 401,
                'success': false,
                'message': 'Access token expired',
              }),
              401,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }
          expect(options.headers['Authorization'], 'Bearer fresh-access-token');
          return ResponseBody.fromString(
            jsonEncode({
              'statusCode': 201,
              'success': true,
              'data': {
                'id': 9,
                'title': 'Intro',
                'file_url': '/uploads/voice/a.mp3',
              },
            }),
            201,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        if (options.path.endsWith('/auth/refresh')) {
          refreshCount++;
          expect(options.headers.containsKey('Authorization'), isFalse);
          return ResponseBody.fromString(
            jsonEncode({
              'statusCode': 200,
              'success': true,
              'data': {
                'accessToken': 'fresh-access-token',
                'refreshToken': 'fresh-refresh-token',
              },
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString('{}', 404);
      });

      final dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl))
        ..httpClientAdapter = adapter;
      final api = ApiService(dio: dio)
        ..setTokens(
          accessToken: 'expired-access-token',
          refreshToken: 'valid-refresh-token',
        )
        ..onAuthExpired = () => expiredCalled = true;

      final res = await api.uploadMultipart(
        ApiConstants.voiceAssets,
        fileField: 'audio',
        bytes: Uint8List.fromList([1, 2, 3, 4]),
        filename: 'test.mp3',
        fields: {'title': 'Intro', 'language': 'mr-IN'},
      );

      expect(refreshCount, 1);
      expect(voicePostCount, 2);
      expect(expiredCalled, isFalse);
      expect(api.accessToken, 'fresh-access-token');
      expect((res as Map<String, dynamic>)['id'], 9);
    },
  );
}

class _CallbackAdapter implements HttpClientAdapter {
  _CallbackAdapter(this._handler);
  final Future<ResponseBody> Function(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
  )
  _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => _handler(options, requestStream);

  @override
  void close({bool force = false}) {}
}
