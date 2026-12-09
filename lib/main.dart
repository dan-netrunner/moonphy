import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/lunar_repository.dart';
import 'data/tarot_service.dart';
import 'domain/lunar_calculator.dart';
import 'l10n/app_strings.dart';
import 'l10n/locale_controller.dart';
import 'pages/about_page.dart';
import 'pages/daily_lunar_page.dart';
import 'pages/monthly_calendar_page.dart';
import 'theme/app_theme.dart';
import 'theme/lunar_rotation_controller.dart';
import 'theme/theme_controller.dart';
import 'utils/url_strategy.dart';
import 'widgets/app_shell.dart';
import 'widgets/tarot_reading_dialog.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureUrlStrategy();
  final themeController = ThemeController();
  final rotationController = LunarRotationController();
  final localeController = LocaleController();
  final tarotService = TarotService();
  await Future.wait([
    themeController.load(),
    rotationController.load(),
    localeController.load(),
    tarotService.clearIfExpired(),
  ]);
  runApp(
    FaseLunarApp(
      themeController: themeController,
      rotationController: rotationController,
      localeController: localeController,
      tarotService: tarotService,
    ),
  );
}

/// Root widget for the Moonphy Web & Mobile application.
class FaseLunarApp extends StatefulWidget {
  const FaseLunarApp({
    super.key,
    this.themeController,
    this.lunarRepository,
    this.rotationController,
    this.tarotService,
    this.localeController,
    this.initialToday,
    this.localeOverride,
    this.initialRoute,
  });

  final ThemeController? themeController;
  final LunarRepository? lunarRepository;
  final LunarRotationController? rotationController;
  final TarotService? tarotService;
  final LocaleController? localeController;
  final DateTime? initialToday;
  final Locale? localeOverride;
  final String? initialRoute;

  @override
  State<FaseLunarApp> createState() => _FaseLunarAppState();
}

class _FaseLunarAppState extends State<FaseLunarApp> {
  late final ThemeController _themeController;
  late final bool _ownsThemeController;
  late final LunarRepository _lunarRepository;
  late final bool _ownsLunarRepository;
  late final LunarRotationController _rotationController;
  late final bool _ownsRotationController;
  late final TarotService _tarotService;
  late final bool _ownsTarotService;
  late final LocaleController _localeController;
  late final bool _ownsLocaleController;

  @override
  void initState() {
    super.initState();
    _ownsThemeController = widget.themeController == null;
    _themeController = widget.themeController ?? ThemeController();
    _ownsLunarRepository = widget.lunarRepository == null;
    _lunarRepository = widget.lunarRepository ?? LunarRepository();
    _ownsRotationController = widget.rotationController == null;
    _rotationController = widget.rotationController ?? LunarRotationController();
    _ownsTarotService = widget.tarotService == null;
    _tarotService = widget.tarotService ?? TarotService();
    _ownsLocaleController = widget.localeController == null;
    _localeController =
        widget.localeController ??
        LocaleController(initialLocale: widget.localeOverride);
  }

  @override
  void dispose() {
    if (_ownsThemeController) {
      _themeController.dispose();
    }
    if (_ownsLunarRepository) {
      _lunarRepository.dispose();
    }
    if (_ownsRotationController) {
      _rotationController.dispose();
    }
    if (_ownsTarotService) {
      _tarotService.dispose();
    }
    if (_ownsLocaleController) {
      _localeController.dispose();
    }
    super.dispose();
  }

  static AppDestination _destinationForRoute(String? routeName) {
    final clean = (routeName ?? '/').toLowerCase().split('?').first;
    if (clean == '/about' || clean == '/about/') {
      return AppDestination.about;
    }
    if (clean == '/calendar' || clean == '/calendar/') {
      return AppDestination.monthly;
    }
    return AppDestination.daily;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_themeController, _localeController]),
      builder: (context, _) {
        final activeLocale = _localeController.locale ?? widget.localeOverride;
        return MaterialApp(
          onGenerateTitle: (context) => AppStrings.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          locale: activeLocale,
          supportedLocales: const [
            Locale('es'),
            Locale('en'),
            Locale('pt'),
            Locale('fr'),
          ],
          localeResolutionCallback: (deviceLocale, supportedLocales) {
            if (activeLocale != null) return activeLocale;
            if (deviceLocale != null) {
              for (final candidate in supportedLocales) {
                if (candidate.languageCode == deviceLocale.languageCode) {
                  return candidate;
                }
              }
            }
            return const Locale('en');
          },
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _themeController.themeMode,
          initialRoute: widget.initialRoute,
          onGenerateInitialRoutes: (initialRouteName) => [
            _buildRoute(RouteSettings(name: initialRouteName)),
          ],
          onGenerateRoute: _buildRoute,
        );
      },
    );
  }

  Route<void> _buildRoute(RouteSettings settings) {
    final initialDest = _destinationForRoute(settings.name);
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => _FaseLunarHome(
        themeController: _themeController,
        lunarRepository: _lunarRepository,
        rotationController: _rotationController,
        tarotService: _tarotService,
        localeController: _localeController,
        initialToday: widget.initialToday,
        initialDestination: initialDest,
      ),
    );
  }
}

class _FaseLunarHome extends StatefulWidget {
  const _FaseLunarHome({
    required this.themeController,
    required this.lunarRepository,
    required this.rotationController,
    required this.tarotService,
    required this.localeController,
    required this.initialDestination,
    this.initialToday,
  });

  final ThemeController themeController;
  final LunarRepository lunarRepository;
  final LunarRotationController rotationController;
  final TarotService tarotService;
  final LocaleController localeController;
  final AppDestination initialDestination;
  final DateTime? initialToday;

  @override
  State<_FaseLunarHome> createState() => _FaseLunarHomeState();
}

class _FaseLunarHomeState extends State<_FaseLunarHome> {
  late final DateTime _today;
  late DateTime _selectedDate;
  late DateTime _displayedMonth;
  late AppDestination _destination;

  @override
  void initState() {
    super.initState();
    _today = LunarCalculator.normalizeDate(
      widget.initialToday ?? DateTime.now(),
    );
    _selectedDate = _today;
    _displayedMonth = DateTime(_today.year, _today.month, 1);
    _destination = widget.initialDestination;
  }

  bool get _isViewingToday {
    if (_destination == AppDestination.about) return true;
    if (_destination == AppDestination.daily) {
      return _selectedDate == _today;
    }
    return _displayedMonth.year == _today.year &&
        _displayedMonth.month == _today.month;
  }

  void _selectDestination(AppDestination next) {
    if (_destination == next) return;
    setState(() {
      _destination = next;
    });
    final targetPath = switch (next) {
      AppDestination.daily => '/',
      AppDestination.monthly => '/calendar',
      AppDestination.about => '/about',
    };
    syncBrowserPath(targetPath);
  }

  void _returnToToday() {
    setState(() {
      _selectedDate = _today;
      _displayedMonth = DateTime(_today.year, _today.month, 1);
    });
  }

  void _handleSelectDate(DateTime date) {
    final normalized = LunarCalculator.normalizeDate(date);
    setState(() {
      _selectedDate = normalized;
      _displayedMonth = DateTime(normalized.year, normalized.month, 1);
    });
  }

  void _handleOpenInDailyView(DateTime date) {
    final normalized = LunarCalculator.normalizeDate(date);
    setState(() {
      _selectedDate = normalized;
      _displayedMonth = DateTime(normalized.year, normalized.month, 1);
      _destination = AppDestination.daily;
    });
    syncBrowserPath('/');
  }

  @override
  Widget build(BuildContext context) {
    final Widget page = switch (_destination) {
      AppDestination.daily => DailyLunarPage(
        selectedDate: _selectedDate,
        today: _today,
        repository: widget.lunarRepository,
        rotationController: widget.rotationController,
        tarotService: widget.tarotService,
        onSelectDate: _handleSelectDate,
      ),
      AppDestination.monthly => MonthlyCalendarPage(
        today: _today,
        selectedDate: _selectedDate,
        displayedMonth: _displayedMonth,
        repository: widget.lunarRepository,
        onChangeMonth: (monthStart) {
          setState(() {
            _displayedMonth = monthStart;
          });
        },
        onSelectDayInMonth: (date) {
          setState(() {
            _selectedDate = LunarCalculator.normalizeDate(date);
          });
        },
        onOpenInDailyView: _handleOpenInDailyView,
      ),
      AppDestination.about => AboutPage(
        onNavigateDaily: () => _selectDestination(AppDestination.daily),
        onNavigateMonthly: () => _selectDestination(AppDestination.monthly),
        onOpenTarot: () {
          TarotReadingDialog.show(
            context,
            tarotService: widget.tarotService,
          );
        },
      ),
    };

    return AppShell(
      destination: _destination,
      onSelectDestination: _selectDestination,
      themeController: widget.themeController,
      localeController: widget.localeController,
      showReturnToToday: !_isViewingToday,
      onReturnToToday: _returnToToday,
      child: page,
    );
  }
}
