/// HTTP/HTTPS proxy settings read from the OS.
class SystemProxy {
  const SystemProxy({this.http, this.https, this.bypass = const []});

  final String? http;
  final String? https;
  final List<String> bypass;

  bool get isEmpty => http == null && https == null;
}

/// Whether standard proxy environment variables are configured.
bool hasProxyEnv(Map<String, String> env) {
  const keys = {'http_proxy', 'https_proxy', 'all_proxy'};
  return env.entries.any(
    (e) => keys.contains(e.key.toLowerCase()) && e.value.trim().isNotEmpty,
  );
}

/// Normalizes a proxy endpoint to `host:port` for `dart:io`'s `PROXY` rule.
/// Returns null for empty values or unsupported schemes such as SOCKS/HTTPS.
String? normalizeProxyHostPort(String? raw) {
  if (raw == null) return null;
  var value = raw.trim();
  if (value.isEmpty) return null;
  final lower = value.toLowerCase();
  if (lower.startsWith('http://')) {
    value = value.substring(7);
  } else if (value.contains('://')) {
    return null;
  }
  value = value.replaceAll(RegExp(r'/+$'), '').trim();
  // KDE kiosks may store host and port separated by whitespace.
  final spaceMatch = RegExp(r'^(\S+)\s+(\d+)$').firstMatch(value);
  if (spaceMatch != null) {
    value = '${spaceMatch.group(1)}:${spaceMatch.group(2)}';
  }
  return value.isEmpty ? null : value;
}

/// Parses Windows WinINET `lpszProxy` and `lpszProxyBypass` strings.
SystemProxy? parseWindowsProxy(String? server, String? bypassRaw) {
  if (server == null || server.trim().isEmpty) return null;
  String? http;
  String? https;
  final trimmed = server.trim();
  if (trimmed.contains('=')) {
    for (final entry in trimmed.split(';')) {
      final sep = entry.indexOf('=');
      if (sep <= 0) continue;
      final scheme = entry.substring(0, sep).trim().toLowerCase();
      final endpoint = normalizeProxyHostPort(entry.substring(sep + 1));
      if (scheme == 'http') http = endpoint;
      if (scheme == 'https') https = endpoint;
    }
    https ??= http;
  } else {
    final endpoint = normalizeProxyHostPort(trimmed);
    http = endpoint;
    https = endpoint;
  }
  final bypass = bypassRaw == null
      ? const <String>[]
      : bypassRaw
            .split(';')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(growable: false);
  final proxy = SystemProxy(http: http, https: https, bypass: bypass);
  return proxy.isEmpty ? null : proxy;
}

/// Returns the `findProxy` directive (`PROXY host:port` or `DIRECT`) for [uri].
String proxyDirectiveFor(Uri uri, SystemProxy? proxy) {
  if (proxy == null || shouldBypassProxy(uri.host, proxy.bypass)) {
    return 'DIRECT';
  }
  final endpoint = switch (uri.scheme.toLowerCase()) {
    'https' => proxy.https ?? proxy.http,
    'http' => proxy.http,
    _ => null,
  };
  return endpoint == null ? 'DIRECT' : 'PROXY $endpoint';
}

/// Whether [host] matches any bypass pattern (`<local>`, glob, or IPv4 CIDR).
bool shouldBypassProxy(String host, List<String> bypass) {
  final target = host.toLowerCase();
  if (target.isEmpty) return true;
  for (final raw in bypass) {
    final pattern = raw.trim().toLowerCase();
    if (pattern.isEmpty) continue;
    if (pattern == '<local>') {
      if (!target.contains('.') || target == '127.0.0.1' || target == '::1') {
        return true;
      }
      continue;
    }
    if (pattern == '*' || target == pattern) return true;
    if (pattern.startsWith('.') && target.endsWith(pattern)) return true;
    if (pattern.contains('*')) {
      final regex = RegExp(
        '^${RegExp.escape(pattern).replaceAll(r'\*', '.*')}\$',
      );
      if (regex.hasMatch(target)) return true;
      continue;
    }
    if (_matchesIpv4Cidr(target, pattern)) return true;
  }
  return false;
}

bool _matchesIpv4Cidr(String host, String pattern) {
  final slash = pattern.indexOf('/');
  if (slash <= 0) return false;
  final prefix = int.tryParse(pattern.substring(slash + 1));
  final ip = _parseIpv4(host);
  final network = _parseIpv4(pattern.substring(0, slash));
  if (prefix == null || prefix < 0 || prefix > 32) return false;
  if (ip == null || network == null) return false;
  final mask = prefix == 0 ? 0 : (0xffffffff << (32 - prefix)) & 0xffffffff;
  return (ip & mask) == (network & mask);
}

int? _parseIpv4(String text) {
  final parts = text.split('.');
  if (parts.length != 4) return null;
  var value = 0;
  for (final part in parts) {
    final octet = int.tryParse(part);
    if (octet == null || octet < 0 || octet > 255) return null;
    value = (value << 8) | octet;
  }
  return value;
}
