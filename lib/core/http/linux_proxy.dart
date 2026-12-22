import 'dart:io';

import 'proxy_rules.dart';

/// Reads Linux desktop HTTP/HTTPS proxy settings from GNOME `gsettings` or
/// KDE `kioslaverc`.
SystemProxy? readLinuxSystemProxy() {
  if (!Platform.isLinux) return null;
  final desktop = Platform.environment['XDG_CURRENT_DESKTOP']?.toLowerCase() ?? '';
  if (desktop.contains('kde')) {
    return _readKdeProxy() ?? _readGnomeProxy();
  }
  return _readGnomeProxy() ?? _readKdeProxy();
}

/// Parses a `gsettings` string list like `['localhost', '127.0.0.0/8']`.
List<String> parseGsettingsList(String raw) => RegExp(r"'([^']*)'")
    .allMatches(raw)
    .map((m) => m.group(1)!.trim())
    .where((e) => e.isNotEmpty)
    .toList(growable: false);

/// Parses the `[Proxy Settings]` section of KDE's `kioslaverc`.
SystemProxy? parseKdeKioslaverc(String content) {
  final values = <String, String>{};
  var inSection = false;
  for (final raw in content.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    if (line.startsWith('[') && line.endsWith(']')) {
      inSection = line == '[Proxy Settings]';
      continue;
    }
    if (!inSection) continue;
    final sep = line.indexOf('=');
    if (sep <= 0) continue;
    values[line.substring(0, sep).trim()] = line.substring(sep + 1).trim();
  }
  if (values['ProxyType'] != '1') return null;
  final http = normalizeProxyHostPort(values['httpProxy']);
  final https = normalizeProxyHostPort(values['httpsProxy']) ?? http;
  final bypass = (values['NoProxyFor'] ?? '')
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList(growable: false);
  final proxy = SystemProxy(http: http, https: https, bypass: bypass);
  return proxy.isEmpty ? null : proxy;
}

SystemProxy? _readGnomeProxy() {
  final mode = _gsettings(['get', 'org.gnome.system.proxy', 'mode']);
  if (_unquote(mode) != 'manual') return null;
  final http = _gnomeEndpoint('http');
  final https = _gnomeEndpoint('https') ?? http;
  final ignoreRaw = _gsettings(['get', 'org.gnome.system.proxy', 'ignore-hosts']);
  final bypass = ignoreRaw == null ? const <String>[] : parseGsettingsList(ignoreRaw);
  final proxy = SystemProxy(http: http, https: https, bypass: bypass);
  return proxy.isEmpty ? null : proxy;
}

String? _gnomeEndpoint(String scheme) {
  final host = _unquote(_gsettings(['get', 'org.gnome.system.proxy.$scheme', 'host']));
  final portRaw = _gsettings(['get', 'org.gnome.system.proxy.$scheme', 'port'])?.trim();
  final port = int.tryParse(portRaw ?? '');
  if (host == null || host.isEmpty || port == null || port <= 0) return null;
  return normalizeProxyHostPort('$host:$port');
}

String? _gsettings(List<String> args) {
  try {
    final result = Process.runSync('gsettings', args);
    if (result.exitCode != 0) return null;
    return result.stdout.toString();
  } on ProcessException {
    return null;
  }
}

SystemProxy? _readKdeProxy() {
  final configHome = Platform.environment['XDG_CONFIG_HOME'];
  final home = Platform.environment['HOME'];
  final base = (configHome != null && configHome.isNotEmpty)
      ? configHome
      : (home != null && home.isNotEmpty ? '$home/.config' : null);
  if (base == null) return null;
  try {
    final file = File('$base/kioslaverc');
    if (!file.existsSync()) return null;
    return parseKdeKioslaverc(file.readAsStringSync());
  } on FileSystemException {
    return null;
  }
}

String? _unquote(String? raw) {
  if (raw == null) return null;
  var value = raw.trim();
  if (value.length >= 2 && value.startsWith("'") && value.endsWith("'")) {
    value = value.substring(1, value.length - 1);
  }
  return value.trim();
}
