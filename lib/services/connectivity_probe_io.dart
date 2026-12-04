import 'dart:async';
import 'dart:io';

/// Probes real internet reachability with a strict timeout so the app never
/// hangs when switching between Wi-Fi, mobile data, or airplane mode.
Future<bool> probeInternetConnection({
  Duration timeout = const Duration(seconds: 3),
}) async {
  const hosts = ['generativelanguage.googleapis.com', 'dns.google'];
  for (final host in hosts) {
    try {
      final result = await InternetAddress.lookup(host).timeout(timeout);
      if (result.isNotEmpty && result.first.rawAddress.isNotEmpty) {
        return true;
      }
    } on SocketException {
      // Try next host.
    } on TimeoutException {
      // Try next host.
    } catch (_) {
      // Ignore unexpected platform errors and try fallback.
    }
  }
  return false;
}
