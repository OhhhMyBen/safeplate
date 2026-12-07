import 'package:flutter/material.dart';
import 'screens/first_time_setup_screen.dart';
import 'screens/main_shell.dart';
import 'state/safeplate_state.dart';
import 'theme/safeplate_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = SafePlateState();
  await state.loadFromPreferences();
  runApp(SafePlateApp(initialState: state, checkConnectivityOnStart: true));
}

class SafePlateApp extends StatefulWidget {
  const SafePlateApp({
    super.key,
    this.initialState,
    this.checkConnectivityOnStart = false,
  });

  final SafePlateState? initialState;
  final bool checkConnectivityOnStart;

  @override
  State<SafePlateApp> createState() => _SafePlateAppState();
}

class _SafePlateAppState extends State<SafePlateApp> {
  late final SafePlateState _state;

  @override
  void initState() {
    super.initState();
    _state = widget.initialState ?? SafePlateState();
    if (widget.initialState == null || widget.checkConnectivityOnStart) {
      _state.checkConnectivity();
    }
  }

  @override
  void dispose() {
    if (widget.initialState == null) {
      _state.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        return MaterialApp(
          title: 'SafePlate',
          debugShowCheckedModeBanner: false,
          theme: SafePlateTheme.fromMode(_state.themeMode),
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: TextScaler.linear(_state.textScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: !_state.hasCompletedSetup
              ? FirstTimeSetupScreen(state: _state)
              : MainShell(state: _state),
        );
      },
    );
  }
}
