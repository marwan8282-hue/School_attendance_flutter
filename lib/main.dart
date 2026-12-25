import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'app_controller.dart';
import 'l10n.dart';
import 'ui/morning_meeting_screen.dart';
import 'pin_lock.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AttendanceApp());
}

class AttendanceApp extends StatefulWidget {
  const AttendanceApp({super.key});

  @override
  State<AttendanceApp> createState() => _AttendanceAppState();
}

class _AttendanceAppState extends State<AttendanceApp> {
  bool _isLocked = false;
  bool _pinChecked = false;
  final AppController controller = AppController();

  @override
  void initState() {
    super.initState();
    _initAll();
    PinService.versionNotifier.addListener(_onPinChanged);
  }

  Future<void> _initAll() async {
    await controller.init();
    final hasPin = await PinService.hasPin();
    if (mounted) {
      setState(() {
        _isLocked = hasPin;
        _pinChecked = true;
      });
    }
  }

  Future<void> _onPinChanged() async {
    final hasPin = await PinService.hasPin();
    if (!hasPin && mounted) {
      setState(() => _isLocked = false);
    }
  }

  @override
  void dispose() {
    PinService.versionNotifier.removeListener(_onPinChanged);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final lang = controller.settings.languageCode;
        final bgColor = Color(controller.settings.appBgColor);

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: tr(lang, 'appTitle'),
          locale: Locale(lang),
          supportedLocales: const [
            Locale('en'),
            Locale('ar'),
            Locale('ko'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: const Color(0xFF00796B),
            scaffoldBackgroundColor: bgColor,
            appBarTheme: const AppBarTheme(
              centerTitle: false,
            ),
          ),
          home: (!_pinChecked || controller.loading)
              ? const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                )
              : (_isLocked
                  ? PinLockScreen(
                      onUnlocked: () => setState(() => _isLocked = false),
                    )
                  : MorningMeetingScreen(controller: controller)),
        );
      },
    );
  }
}
