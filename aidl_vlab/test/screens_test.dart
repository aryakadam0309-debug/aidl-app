import 'dart:io';

import 'package:aidl_vlab/data/experiments.dart';
import 'package:aidl_vlab/data/models.dart';
import 'package:aidl_vlab/main.dart';
import 'package:aidl_vlab/screens/experiment_screen.dart';
import 'package:aidl_vlab/sims/sim_registry.dart';
import 'package:aidl_vlab/state/app_state.dart';
import 'package:aidl_vlab/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Smoke + screenshot tests. Run with `flutter test --update-goldens` to
/// regenerate PNGs in test/goldens for visual review.
Future<void> _loadFonts() async {
  final root = '${Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['HOME']}/flutter'}/bin/cache/artifacts/material_fonts';
  final roboto = FontLoader('Roboto');
  for (final w in ['Regular', 'Medium', 'Bold', 'Black', 'Italic']) {
    final f = File('$root/Roboto-$w.ttf');
    if (f.existsSync()) roboto.addFont(Future.value(ByteData.view(f.readAsBytesSync().buffer)));
  }
  await roboto.load();
  final icons = FontLoader('MaterialIcons');
  final f = File('$root/MaterialIcons-Regular.otf');
  if (f.existsSync()) icons.addFont(Future.value(ByteData.view(f.readAsBytesSync().buffer)));
  await icons.load();
}

Future<AppState> _state() async {
  SharedPreferences.setMockInitialValues({});
  final s = AppState();
  await s.load();
  return s;
}

void _phone(WidgetTester t, {double h = 915}) {
  t.view.physicalSize = Size(412 * 2, h * 2);
  t.view.devicePixelRatio = 2;
}

void main() {
  setUpAll(_loadFonts);

  for (final tab in [0, 1, 2, 3]) {
    testWidgets('tab $tab', (t) async {
      _phone(t);
      final s = await _state();
      await t.pumpWidget(AidlApp(state: s));
      await t.pump(const Duration(milliseconds: 100));
      if (tab > 0) {
        await t.tap(find.text(['Home', 'Labs', 'Progress', 'Profile'][tab]).last);
      }
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 120));
      }
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/tab_$tab.png'));
    });
  }

  for (final step in [LabStep.aim, LabStep.theory, LabStep.preTest, LabStep.procedure, LabStep.simulation]) {
    testWidgets('experiment step ${step.name}', (t) async {
      _phone(t);
      final s = await _state();
      await t.pumpWidget(
        AppScope(
          state: s,
          child: MaterialApp(
            theme: buildTheme(),
            debugShowCheckedModeBanner: false,
            home: ExperimentScreen(exp: experimentBySlug['linear-algebra']!, initialStep: step),
          ),
        ),
      );
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 120));
      }
      if (step == LabStep.preTest) {
        await t.tap(find.byType(AnimatedContainer).at(8));
        await t.pump();
        await t.tap(find.text('Check'));
        for (var i = 0; i < 4; i++) {
          await t.pump(const Duration(milliseconds: 120));
        }
      }
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/step_${step.name}.png'));
    });
  }

  for (final slug in ['linear-algebra', 'numerical-methods']) {
    testWidgets('unit 1 theory $slug', (t) async {
      _phone(t, h: 3200);
      final s = await _state();
      await t.pumpWidget(
        AppScope(
          state: s,
          child: MaterialApp(
            theme: buildTheme(),
            debugShowCheckedModeBanner: false,
            home: ExperimentScreen(exp: experimentBySlug[slug]!, initialStep: LabStep.theory),
          ),
        ),
      );
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 120));
      }
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/theory_$slug.png'));
      expect(t.takeException(), isNull);
    });
  }

  for (final e in experiments) {
    testWidgets('sim ${e.slug}', (t) async {
      _phone(t, h: 1700);
      final s = await _state();
      await t.pumpWidget(
        AppScope(
          state: s,
          child: MaterialApp(
            theme: buildTheme(),
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: SingleChildScrollView(padding: const EdgeInsets.all(20), child: buildSimulation(e.slug)),
            ),
          ),
        ),
      );
      // Run real async work (OCR image decode) then animate a while.
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
      for (var i = 0; i < 40; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
      final play = find.byIcon(Icons.play_arrow_rounded);
      if (play.evaluate().isNotEmpty) {
        await t.tap(play.first);
        for (var i = 0; i < 60; i++) {
          await t.pump(const Duration(milliseconds: 50));
        }
      }
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
      await t.pump(const Duration(milliseconds: 50));
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/sim_${e.slug}.png'));
      expect(t.takeException(), isNull);
    });
  }
}
