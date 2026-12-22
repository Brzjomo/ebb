import 'dart:io';

import 'package:clock/clock.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import 'linux_proxy.dart';
import 'proxy_rules.dart';
import 'windows_proxy.dart';

/// Builds an [http.Client] that respects proxy environment variables first and
/// falls back to Windows / Linux desktop proxy settings.
http.Client createSystemHttpClient({
  Duration cacheTtl = const Duration(seconds: 10),
}) {
  final reader = _CachedSystemProxy(cacheTtl);
  final io = HttpClient()
    ..findProxy = (uri) {
      if (hasProxyEnv(Platform.environment)) {
        return HttpClient.findProxyFromEnvironment(uri);
      }
      if (!Platform.isWindows && !Platform.isLinux) {
        return HttpClient.findProxyFromEnvironment(uri);
      }
      return proxyDirectiveFor(uri, reader.read());
    };
  return IOClient(io);
}

class _CachedSystemProxy {
  _CachedSystemProxy(this._ttl);

  final Duration _ttl;
  DateTime? _readAt;
  SystemProxy? _cached;

  SystemProxy? read() {
    final now = clock.now();
    final readAt = _readAt;
    if (readAt != null && now.difference(readAt) < _ttl) return _cached;
    _readAt = now;
    _cached = Platform.isWindows
        ? readWindowsSystemProxy()
        : readLinuxSystemProxy();
    return _cached;
  }
}
