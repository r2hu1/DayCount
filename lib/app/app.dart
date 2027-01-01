import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quick_actions/quick_actions.dart';

import '../core/design_system/daycount_theme.dart';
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

    // Deep links (daycount://event/<id>, daycount://new?mode=..., daycount://widgets)
    try {
      final appLinks = AppLinks();
      final initial = await appLinks.getInitialLink();
      if (initial != null) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _handleDeepLink(initial),
        );
      }
      _linkSub = appLinks.uriLinkStream.listen(_handleDeepLink);
    } catch (_) {
      // Safe fallback in test environments.
    }

    // Long-press launcher shortcuts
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
    } catch (_) {
      // Safe fallback in test environments.
    }
  }

  Future<void> _handleDeepLink(Uri uri) async {
    if (uri.scheme != 'daycount') return;
    final ctx = _navKey.currentContext;
    if (ctx == null) return;

    if (uri.host == 'event' && uri.pathSegments.isNotEmpty) {
      final id = uri.pathSegments.first;
      final exists = await ref.read(databaseProvider).getEventById(id);
      if (!mounted || !ctx.mounted) return;
      if (exists == null || exists.deletedAt != null) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          const SnackBar(content: Text('That date no longer exists.')),
        );
        return;
      }
      _navKey.currentState?.push(
        MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: id)),
      );
    } else if (uri.host == 'new') {
      final modeParam = uri.queryParameters['mode'];
      final mode = modeParam == 'since' ? EventMode.since : EventMode.until;
      AddEditEventSheet.show(ctx, initialMode: mode);
    } else if (uri.host == 'widgets') {
      _navKey.currentState?.push(
        MaterialPageRoute(builder: (_) => const WidgetGalleryScreen()),
      );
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
    final themeMode = switch (settings.themeMode) {
      AppThemeMode.system => ThemeMode.system,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
    };

    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        final lightTheme = DayCountTheme.buildLight(
          dynamicScheme: settings.useDynamicColor ? lightDynamic : null,
        );
        final darkTheme = DayCountTheme.buildDark(
          trueBlack: settings.useTrueBlack,
          dynamicScheme: settings.useDynamicColor ? darkDynamic : null,
        );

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
            statusBarIconBrightness:
                isDarkUI ? Brightness.light : Brightness.dark,
            systemNavigationBarIconBrightness:
                isDarkUI ? Brightness.light : Brightness.dark,
          ),
          child: MaterialApp(
            navigatorKey: _navKey,
            title: 'DayCount',
            debugShowCheckedModeBanner: false,
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: themeMode,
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
      },
    );
  }
}
