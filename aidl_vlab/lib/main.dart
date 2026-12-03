import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/shell.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.dark),
  );
  final state = AppState();
  await state.load();
  runApp(AidlApp(state: state));
}

class AidlApp extends StatelessWidget {
  final AppState state;
  const AidlApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(title: 'AI-DL Virtual Lab', debugShowCheckedModeBanner: false, theme: buildTheme(), home: const AppShell()),
    );
  }
}
