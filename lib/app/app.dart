import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quick_actions/quick_actions.dart';

import '../core/design_system/daycount_theme.dart';
import '../core/design_system/ref_components.dart';
import '../core/models/enums.dart';
import '../core/models/local_date.dart';
import '../features/event_detail/event_detail_screen.dart';
import '../features/event_editor/add_edit_event_sheet.dart';
import '../features/home/home_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/widget_gallery/widget_gallery_screen.dart';
import '../l10n/app_localizations.dart';
import 'providers.dart';

class DayCountApp extends ConsumerStatefulWidget {
  const DayCountApp({super.key});

  @override
  ConsumerState<DayCountApp> createState() => _DayCountAppState();
}

class _DayCountAppState extends ConsumerState<DayCountApp>
    with WidgetsBindingObserver {
  final _navKey = GlobalKey<NavigatorState>();
  StreamSubscription<Uri>? _linkSub;
  String? _lastResumeDate;
  String? _lastHandledUri;
  DateTime? _lastHandledAt;
  Uri? _pendingDeepLink;
  String? _activeDetailEventId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lastResumeDate = LocalDate.fromDateTime(DateTime.now()).toIsoString();
    _initPlatformHooks();
  }

  Future<void> _initPlatformHooks() async {
    final actions = ref.read(dayCountActionsProvider);
    await ref.read(reminderSchedulerProvider).initialize(
      onTap: (payload) {
        final uri = Uri.tryParse(payload);
        if (uri != null) _handleDeepLink(uri);
      },
    );
    await actions.recordAppOpen();

    try {
      final appLinks = AppLinks();
      // uriLinkStream emits the initial link on Android; dedup guards handle any repeat.
      _linkSub = appLinks.uriLinkStream.listen(_handleDeepLink);
      final initial = await appLinks.getInitialLink();
      if (initial != null) _handleDeepLink(initial);
    } catch (_) {}

    try {
      const quickActions = QuickActions();
      await quickActions.initialize((type) {
        if (type == 'new_until') {
          _handleDeepLink(Uri.parse('daycount://new?mode=until'));
        } else if (type == 'new_since') {
          _handleDeepLink(Uri.parse('daycount://new?mode=since'));
        }
      });
      await quickActions.setShortcutItems(const [
        ShortcutItem(type: 'new_until', localizedTitle: 'New "Until" date'),
        ShortcutItem(type: 'new_since', localizedTitle: 'New "Since" date'),
      ]);
    } catch (_) {}
  }

  Future<void> _handleDeepLink(Uri uri) async {
    if (uri.scheme != 'daycount') return;

    // Guard against duplicate emissions from app_links (getInitialLink + uriLinkStream).
    final key = uri.toString();
    final now = DateTime.now();
    if (_lastHandledUri == key &&
        _lastHandledAt != null &&
        now.difference(_lastHandledAt!) < const Duration(milliseconds: 1500)) {
      return;
    }
    _lastHandledUri = key;
    _lastHandledAt = now;

    // Defer deep-link navigation until settings (theme + onboarding) finish loading
    // so we don't flash the wrong theme or push onto the empty loading scaffold.
    if (!ref.read(settingsRawProvider).hasValue) {
      _pendingDeepLink = uri;
      return;
    }

    final ctx = _navKey.currentContext;
    if (ctx == null) return;

    if (uri.host == 'event' && uri.pathSegments.isNotEmpty) {
      final id = uri.pathSegments.first;
      if (_activeDetailEventId == id) return;
      final exists = await ref.read(databaseProvider).getEventById(id);
      if (!mounted || !ctx.mounted) return;
      if (exists == null || exists.deletedAt != null) {
        showRefSnackbar(ctx, 'That date no longer exists.');
        return;
      }
      _activeDetailEventId = id;
      await _navKey.currentState?.push(
        MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: id)),
      );
      if (_activeDetailEventId == id) _activeDetailEventId = null;
    } else if (uri.host == 'new') {
      final modeParam = uri.queryParameters['mode'];
      final mode = modeParam == 'since' ? EventMode.since : EventMode.until;
      AddEditEventSheet.show(ctx, initialMode: mode);
    } else if (uri.host == 'widgets') {
      WidgetGalleryScreen.show(ctx);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final today = LocalDate.fromDateTime(DateTime.now()).toIsoString();
      if (_lastResumeDate != today) {
        _lastResumeDate = today;
        ref.read(dayCountActionsProvider).recordAppOpen();
      }
    }
  }

  @override
  void dispose() {
    _linkSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final rawAsync = ref.watch(settingsRawProvider);
    if (rawAsync.hasValue && _pendingDeepLink != null) {
      final pending = _pendingDeepLink!;
      _pendingDeepLink = null;
      _lastHandledUri = null;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _handleDeepLink(pending),
      );
    }
    final themeMode = switch (settings.themeMode) {
      AppThemeMode.system => ThemeMode.system,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
    };

    final effectiveBrightness = switch (themeMode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system => MediaQuery.platformBrightnessOf(context),
    };
    final isDarkUI = effectiveBrightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: const Color(0x00000000),
        systemNavigationBarColor: const Color(0x00000000),
        statusBarIconBrightness: isDarkUI ? Brightness.light : Brightness.dark,
        systemNavigationBarIconBrightness:
            isDarkUI ? Brightness.light : Brightness.dark,
      ),
      child: MaterialApp(
        navigatorKey: _navKey,
        title: 'DayCount',
        debugShowCheckedModeBanner: false,
        theme: DayCountTheme.buildLight(),
        darkTheme: DayCountTheme.buildDark(),
        themeMode: themeMode,
        themeAnimationDuration: Duration.zero,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: rawAsync.when(
          loading: () => const Scaffold(body: SizedBox.shrink()),
          error: (_, _) => const HomeScreen(),
          data: (_) => settings.onboardingCompleted
              ? const HomeScreen()
              : const OnboardingScreen(),
        ),
      ),
    );
  }
}
