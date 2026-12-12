import 'package:flutter/material.dart';
import 'app.dart';
import 'utils/auth_session_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sessionStore = await SharedPrefsAuthSessionStore.create();
  final initialSession = sessionStore.readSession();
  runApp(
    RbsSmartCallingApp(
      sessionStore: sessionStore,
      initialSession: initialSession,
    ),
  );
}
