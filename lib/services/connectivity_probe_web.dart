import 'dart:js_interop';

@JS('navigator.onLine')
external bool get _navigatorOnLine;

Future<bool> probeInternetConnection({
  Duration timeout = const Duration(seconds: 3),
}) async {
  try {
    return _navigatorOnLine;
  } catch (_) {
    return false;
  }
}
