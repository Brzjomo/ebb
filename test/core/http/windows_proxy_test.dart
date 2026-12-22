import 'dart:io';

import 'package:ebb/core/http/windows_proxy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'readWindowsSystemProxy invokes WinHTTP without throwing',
    () {
      final proxy = readWindowsSystemProxy();
      if (proxy != null) {
        expect(proxy.isEmpty, isFalse);
      }
    },
    skip: !Platform.isWindows,
  );
}
