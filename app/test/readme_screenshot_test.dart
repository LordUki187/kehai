// README-screenshot generator — run with --update-goldens to
// (re)render docs/screenshots. These render-only checks are skipped during
// a normal test run.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:couples_app/domain/models/ambient_line.dart';
import 'package:couples_app/domain/models/device_status.dart';
import 'package:couples_app/domain/models/heart_rate_sample.dart';
import 'package:couples_app/domain/models/now_playing.dart';
import 'package:couples_app/domain/models/partner_status.dart';
import 'package:couples_app/data/services/portal/portal_engine.dart';
import 'package:couples_app/data/services/prefs_service.dart';
import 'package:couples_app/ui/core/theme/app_theme.dart';
import 'package:couples_app/ui/features/home/views/mini_partner_window.dart';
import 'package:couples_app/ui/features/portal/portal_call_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:couples_app/domain/models/countdown.dart';
import 'package:couples_app/domain/models/note.dart';
import 'package:couples_app/domain/models/note_color.dart';
import 'package:couples_app/ui/core/strings/app_strings.dart';
import 'package:couples_app/ui/core/widgets/bevel_box.dart';
import 'package:couples_app/ui/core/widgets/pixel_button.dart';
import 'package:couples_app/ui/core/widgets/retro_window.dart';
import 'package:couples_app/ui/features/calendar/calendar_view_model.dart';
import 'package:couples_app/ui/features/calendar/calendar_window.dart';
import 'package:couples_app/ui/features/home/views/anniversary_chip.dart';
import 'package:couples_app/ui/features/home/views/countdown_row.dart';
import 'package:couples_app/ui/features/home/views/my_mood_window.dart';
import 'package:couples_app/ui/features/home/views/note_card.dart';
import 'package:couples_app/ui/features/home/views/partner_card.dart';

import 'support/fake_event_repository.dart';

class _StillSurface extends ChangeNotifier implements PortalCallSurface {
  @override
  PortalState get state => PortalState.idle;
  @override
  String? get lastError => null;
  @override
  String? get partnerId => null;
  @override
  Null get localRenderer => null;
  @override
  Null get remoteRenderer => null;
  @override
  Future<void> knock() async {}
  @override
  Future<void> accept() async {}
  @override
  Future<void> decline() async {}
  @override
  Future<void> hangUp() async {}
}

Future<ByteData> _readFont(Directory directory, String filename) async {
  final bytes = await File('${directory.path}/$filename').readAsBytes();
  return ByteData.sublistView(bytes);
}

Future<void> _loadScreenshotFont() async {
  var directory = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    final fonts = Directory(
      '${directory.path}/bin/cache/artifacts/material_fonts',
    );
    if (fonts.existsSync()) {
      final text = FontLoader('ScreenshotSans')
        ..addFont(_readFont(fonts, 'roboto-regular.ttf'));
      final icons = FontLoader('MaterialIcons')
        ..addFont(_readFont(fonts, 'materialicons-regular.otf'));
      await Future.wait([text.load(), icons.load()]);
      return;
    }
    directory = directory.parent;
  }
  throw StateError('Flutter material fonts not found');
}

ThemeData _screenshotTheme() {
  final theme = AppTheme.dark();
  return theme.copyWith(
    textTheme: theme.textTheme.apply(fontFamily: 'ScreenshotSans'),
    primaryTextTheme: theme.primaryTextTheme.apply(
      fontFamily: 'ScreenshotSans',
    ),
  );
}

void main() {
  setUpAll(() async {
    if (autoUpdateGoldenFiles) await _loadScreenshotFont();
  });

  // Render-only: these exist to (re)generate the README images, not to
  // gate the suite — a normal `flutter test` run skips them so an
  // intentional UI change never fails CI over a stale docs pixel.
  // Regenerate with: flutter test --update-goldens test/readme_screenshot_test.dart
  testWidgets('render the mini card for the README', (tester) async {
    if (!autoUpdateGoldenFiles) return;
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(480, 300);
    addTearDown(tester.view.reset);

    final phone = DeviceStatus(
      id: 'd1',
      ownerId: 'mio',
      name: "mio's phone",
      kind: 'phone',
      lastSeen: DateTime.now().toUtc(),
      nowPlaying: const NowPlaying(
        title: 'Plastic Love',
        artist: 'Mariya Takeuchi',
        album: '',
        player: 'Spotify',
        state: NowPlayingState.playing,
      ),
      idleSeconds: 12,
      battery: 67,
      heartRate: HeartRateSample(bpm: 72, at: DateTime.now().toUtc()),
      stepsToday: 6124,
    );

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _screenshotTheme(),
        builder: (context, child) => DefaultTextStyle(
          style: DefaultTextStyle.of(context).style
              .copyWith(fontFamily: 'ScreenshotSans'),
          child: child ?? const SizedBox.shrink(),
        ),
        home: Scaffold(
          backgroundColor: Colors.transparent,
          body: MiniPartnerWindow(
            partnerName: 'mio',
            status: PartnerStatus(
              userId: 'mio',
              moodId: 'cozy',
              note: '',
              sourceKind: SourceKind.phone,
              updated: DateTime.now(),
            ),
            phoneOnline: true,
            desktopOnline: false,
            ambientLine: const AmbientLine(
              kind: AmbientLineKind.nowPlaying,
              text: '♪ Plastic Love — Mariya Takeuchi',
            ),
            onSendPing: () {},
            partnerDevices: [phone],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await expectLater(
      find.byType(MiniPartnerWindow),
      matchesGoldenFile('../../docs/screenshots/mini-card.png'),
    );
  });

  testWidgets('render the portal curtain for the README', (tester) async {
    if (!autoUpdateGoldenFiles) return;
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(720, 960);
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = PrefsService(await SharedPreferences.getInstance());

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _screenshotTheme(),
        builder: (context, child) => DefaultTextStyle(
          style: DefaultTextStyle.of(context).style
              .copyWith(fontFamily: 'ScreenshotSans'),
          child: child ?? const SizedBox.shrink(),
        ),
        home: PortalCallScreen(engine: _StillSurface(), prefs: prefs),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    await expectLater(
      find.byType(PortalCallScreen),
      matchesGoldenFile('../../docs/screenshots/portal-curtain.png'),
    );
  });

  testWidgets('render the desktop spread for the README', (tester) async {
    if (!autoUpdateGoldenFiles) return;
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(1918, 1098);
    addTearDown(tester.view.reset);

    final now = DateTime(2026, 8, 24);
    final events = FakeEventRepository();
    await events.create(
      coupleId: 'couple1',
      title: 'dinner date',
      starts: DateTime(2026, 8, 25, 19),
    );
    final calendar = CalendarViewModel(
      authRepository: loggedInAuthRepository(),
      eventRepository: events,
      now: now,
    );
    await calendar.init();
    addTearDown(calendar.dispose);

    final noteController = TextEditingController(
      text: 'wrapped in the big blanket, come home soon',
    );
    addTearDown(noteController.dispose);
    final phone = DeviceStatus(
      id: 'd1',
      ownerId: 'mio',
      name: "mio's phone",
      kind: 'phone',
      lastSeen: DateTime.now().toUtc(),
      nowPlaying: const NowPlaying(
        title: 'Plastic Love',
        artist: 'Mariya Takeuchi',
        album: '',
        player: 'Spotify',
        state: NowPlayingState.playing,
      ),
      idleSeconds: 12,
      battery: 67,
      heartRate: HeartRateSample(bpm: 72, at: DateTime.now().toUtc()),
      stepsToday: 6124,
    );

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _screenshotTheme(),
        builder: (context, child) => DefaultTextStyle(
          style: DefaultTextStyle.of(context).style
              .copyWith(fontFamily: 'ScreenshotSans'),
          child: child ?? const SizedBox.shrink(),
        ),
        home: Scaffold(
          key: const Key('readme-desktop-spread'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 380,
                  child: Column(
                    children: [
                      PartnerCard(
                        partnerName: 'mio',
                        status: PartnerStatus(
                          userId: 'mio',
                          moodId: 'cozy',
                          note: 'wrapped in the big blanket, come home soon',
                          sourceKind: SourceKind.phone,
                          updated: DateTime.now(),
                        ),
                        phoneOnline: true,
                        desktopOnline: false,
                        ambientLine: const AmbientLine(
                          kind: AmbientLineKind.nowPlaying,
                          text: '♪ Plastic Love — Mariya Takeuchi',
                        ),
                        partnerDevices: [phone],
                        onSendPing: (_) {},
                      ),
                      const SizedBox(height: 12),
                      MyMoodWindow(
                        selectedMoodId: 'happy',
                        onSelectMood: (_) {},
                        noteController: noteController,
                        onNoteChanged: (_) {},
                        onSaveNote: (_) {},
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 270,
                  child: Column(
                    children: [
                      RetroWindow(
                        title: AppStrings.countdownsTitle,
                        child: Column(
                          children: [
                            AnniversaryChip(
                              anniversary: null,
                              onTap: () {},
                              now: now,
                            ),
                            const SizedBox(height: 12),
                            CountdownRow(
                              countdown: Countdown(
                                id: 'c1',
                                coupleId: 'couple1',
                                title: 'trip to Kyoto',
                                date: DateTime(2026, 10, 10),
                              ),
                              highlighted: true,
                              now: now,
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: PixelButton(
                                primary: true,
                                icon: Icons.add,
                                label: AppStrings.addCountdown,
                                onPressed: () {},
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      CalendarWindow(viewModel: calendar),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 230,
                  child: Column(
                    children: [
                      RetroWindow(
                        title: AppStrings.notesTitle,
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: NoteCard(
                                note: const Note(
                                  id: 'n1',
                                  coupleId: 'couple1',
                                  title: 'before saturday',
                                  body: 'buy film for the camera, and matcha for us',
                                  color: NoteColor.mint,
                                  pinned: true,
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: PixelButton(
                                primary: true,
                                icon: Icons.add,
                                label: AppStrings.addNote,
                                onPressed: () {},
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      RetroWindow(
                        title: AppStrings.thumbKissTitle,
                        child: Column(
                          children: [
                            Text(
                              AppStrings.thumbKissHint,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            AspectRatio(
                              aspectRatio: 1,
                              child: const BevelBox(child: SizedBox()),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await expectLater(
      find.byKey(const Key('readme-desktop-spread')),
      matchesGoldenFile('../../docs/screenshots/desktop-spread.png'),
    );
  });
}
