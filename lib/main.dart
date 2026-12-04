import 'package:flutter/material.dart';
import 'screens/first_time_setup_screen.dart';
import 'screens/main_shell.dart';
import 'state/safeplate_state.dart';
import 'theme/safeplate_theme.dart';

void main() {
  runApp(const SafePlateApp());
}

class SafePlateApp extends StatefulWidget {
  const SafePlateApp({super.key, this.initialState});

  final SafePlateState? initialState;

  @override
  State<SafePlateApp> createState() => _SafePlateAppState();
}

class _SafePlateAppState extends State<SafePlateApp> {
  late final SafePlateState _state;

  @override
  void initState() {
    super.initState();
    _state = widget.initialState ?? SafePlateState();
    if (widget.initialState == null) {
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
    return MaterialApp(
      title: 'SafePlate',
      debugShowCheckedModeBanner: false,
      theme: SafePlateTheme.light(),
      home: ListenableBuilder(
        listenable: _state,
        builder: (context, _) {
          if (!_state.hasCompletedSetup) {
            return FirstTimeSetupScreen(state: _state);
          }
          return MainShell(state: _state);
        },
      ),
    );
  }
}
