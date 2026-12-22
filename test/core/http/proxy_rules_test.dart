import 'package:ebb/core/http/linux_proxy.dart';
import 'package:ebb/core/http/proxy_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hasProxyEnv detects standard proxy variables case-insensitively', () {
    expect(hasProxyEnv({}), isFalse);
    expect(hasProxyEnv({'HTTPS_PROXY': '  '}), isFalse);
    expect(hasProxyEnv({'https_proxy': 'http://127.0.0.1:7892'}), isTrue);
    expect(hasProxyEnv({'ALL_PROXY': 'http://127.0.0.1:7890'}), isTrue);
  });

  test('normalizeProxyHostPort accepts http or bare endpoints only', () {
    expect(normalizeProxyHostPort('127.0.0.1:7892'), '127.0.0.1:7892');
    expect(normalizeProxyHostPort('http://127.0.0.1:7892/'), '127.0.0.1:7892');
    expect(normalizeProxyHostPort('127.0.0.1 7892'), '127.0.0.1:7892');
    expect(normalizeProxyHostPort('socks5://127.0.0.1:7892'), isNull);
    expect(normalizeProxyHostPort('https://proxy.example:443'), isNull);
    expect(normalizeProxyHostPort(' '), isNull);
  });

  test('parseWindowsProxy handles single and per-scheme servers', () {
    final single = parseWindowsProxy('127.0.0.1:7892', 'localhost;127.*;<local>');
    expect(single, isNotNull);
    expect(
      proxyDirectiveFor(Uri.parse('https://open.er-api.com/v6/latest/CNY'), single),
      'PROXY 127.0.0.1:7892',
    );
    expect(proxyDirectiveFor(Uri.parse('http://localhost:8080'), single), 'DIRECT');
    expect(proxyDirectiveFor(Uri.parse('http://127.0.0.1:8080'), single), 'DIRECT');
    expect(proxyDirectiveFor(Uri.parse('http://intranet/api'), single), 'DIRECT');

    final split = parseWindowsProxy(
      'http=127.0.0.1:7890;https=127.0.0.1:7891;socks=127.0.0.1:7892',
      null,
    );
    expect(
      proxyDirectiveFor(Uri.parse('http://example.com'), split),
      'PROXY 127.0.0.1:7890',
    );
    expect(
      proxyDirectiveFor(Uri.parse('https://example.com'), split),
      'PROXY 127.0.0.1:7891',
    );

    final httpOnly = parseWindowsProxy('http=127.0.0.1:7890', null);
    expect(
      proxyDirectiveFor(Uri.parse('https://example.com'), httpOnly),
      'PROXY 127.0.0.1:7890',
    );

    expect(parseWindowsProxy('socks=127.0.0.1:7892', null), isNull);
  });

  test('shouldBypassProxy supports wildcards, suffix dots, and IPv4 CIDR', () {
    const rules = ['*.local', '.corp.example', '10.0.0.0/8', '192.168.1.*'];
    expect(shouldBypassProxy('nas.local', rules), isTrue);
    expect(shouldBypassProxy('api.corp.example', rules), isTrue);
    expect(shouldBypassProxy('10.23.4.5', rules), isTrue);
    expect(shouldBypassProxy('192.168.1.42', rules), isTrue);
    expect(shouldBypassProxy('open.er-api.com', rules), isFalse);
    expect(shouldBypassProxy('172.16.0.1', rules), isFalse);
  });

  test('parses GNOME ignore-hosts and KDE kioslaverc', () {
    expect(
      parseGsettingsList("['localhost', '127.0.0.0/8', '::1']"),
      ['localhost', '127.0.0.0/8', '::1'],
    );
    final kde = parseKdeKioslaverc('''
[Proxy Settings]
ProxyType=1
httpProxy=http://127.0.0.1 7890
httpsProxy=http://127.0.0.1:7891
NoProxyFor=localhost,127.0.0.0/8
''');
    expect(kde, isNotNull);
    expect(
      proxyDirectiveFor(Uri.parse('http://example.com'), kde),
      'PROXY 127.0.0.1:7890',
    );
    expect(
      proxyDirectiveFor(Uri.parse('https://open.er-api.com'), kde),
      'PROXY 127.0.0.1:7891',
    );
    expect(proxyDirectiveFor(Uri.parse('http://127.0.0.1'), kde), 'DIRECT');
    expect(parseKdeKioslaverc('[Proxy Settings]\nProxyType=0\n'), isNull);
  });
}
