import 'dart:ffi';
import 'dart:io';

import 'proxy_rules.dart';

final class _WinHttpIeProxyConfig extends Struct {
  @Int32()
  external int autoDetect;
  external Pointer<Uint16> autoConfigUrl;
  external Pointer<Uint16> proxy;
  external Pointer<Uint16> proxyBypass;
}

typedef _GetIeProxyConfigNative = Int32 Function(Pointer<_WinHttpIeProxyConfig>);
typedef _GetIeProxyConfigDart = int Function(Pointer<_WinHttpIeProxyConfig>);
typedef _GetProcessHeapNative = Pointer<Void> Function();
typedef _GetProcessHeapDart = Pointer<Void> Function();
typedef _HeapAllocNative = Pointer<Void> Function(
  Pointer<Void>,
  Uint32,
  IntPtr,
);
typedef _HeapAllocDart = Pointer<Void> Function(Pointer<Void>, int, int);
typedef _HeapFreeNative = Int32 Function(Pointer<Void>, Uint32, Pointer<Void>);
typedef _HeapFreeDart = int Function(Pointer<Void>, int, Pointer<Void>);
typedef _GlobalFreeNative = Pointer<Void> Function(Pointer<Void>);
typedef _GlobalFreeDart = Pointer<Void> Function(Pointer<Void>);

const _heapZeroMemory = 0x00000008;

/// Reads the active Windows user HTTP/HTTPS proxy settings via WinHTTP,
/// avoiding console window flashes from spawning `reg.exe`.
SystemProxy? readWindowsSystemProxy() {
  if (!Platform.isWindows) return null;
  try {
    final winhttp = DynamicLibrary.open('winhttp.dll');
    final kernel32 = DynamicLibrary.open('kernel32.dll');
    final getConfig = winhttp
        .lookupFunction<_GetIeProxyConfigNative, _GetIeProxyConfigDart>(
          'WinHttpGetIEProxyConfigForCurrentUser',
        );
    final getHeap = kernel32
        .lookupFunction<_GetProcessHeapNative, _GetProcessHeapDart>(
          'GetProcessHeap',
        );
    final heapAlloc = kernel32
        .lookupFunction<_HeapAllocNative, _HeapAllocDart>('HeapAlloc');
    final heapFree = kernel32.lookupFunction<_HeapFreeNative, _HeapFreeDart>(
      'HeapFree',
    );
    final globalFree = kernel32
        .lookupFunction<_GlobalFreeNative, _GlobalFreeDart>('GlobalFree');

    final heap = getHeap();
    final config = heapAlloc(
      heap,
      _heapZeroMemory,
      sizeOf<_WinHttpIeProxyConfig>(),
    ).cast<_WinHttpIeProxyConfig>();
    if (config == nullptr) return null;
    try {
      if (getConfig(config) == 0) return null;
      final server = _readUtf16(config.ref.proxy);
      final bypass = _readUtf16(config.ref.proxyBypass);
      return parseWindowsProxy(server, bypass);
    } finally {
      _freeGlobal(globalFree, config.ref.autoConfigUrl);
      _freeGlobal(globalFree, config.ref.proxy);
      _freeGlobal(globalFree, config.ref.proxyBypass);
      heapFree(heap, 0, config.cast());
    }
  } on Object {
    return null;
  }
}

void _freeGlobal(_GlobalFreeDart globalFree, Pointer<Uint16> ptr) {
  if (ptr != nullptr) globalFree(ptr.cast());
}

String? _readUtf16(Pointer<Uint16> ptr) {
  if (ptr == nullptr) return null;
  final units = <int>[];
  for (var i = 0; ; i++) {
    final code = ptr[i];
    if (code == 0) break;
    units.add(code);
  }
  return units.isEmpty ? null : String.fromCharCodes(units);
}
