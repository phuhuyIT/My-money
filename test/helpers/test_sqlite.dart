import 'dart:ffi';

import 'package:sqlite3/open.dart';

bool _configured = false;

/// Ensures `libsqlite3` can be loaded in Linux `flutter test` environments where
/// only `libsqlite3.so.0` (without the `-dev` unversioned symlink) is present.
void ensureTestSqliteLoaded() {
  if (_configured) return;
  _configured = true;

  open.overrideFor(OperatingSystem.linux, () {
    const candidates = <String>[
      'libsqlite3.so',
      'libsqlite3.so.0',
      '/lib/x86_64-linux-gnu/libsqlite3.so.0',
      '/usr/lib/x86_64-linux-gnu/libsqlite3.so.0',
    ];
    for (final path in candidates) {
      try {
        return DynamicLibrary.open(path);
      } on ArgumentError {
        // Try next candidate
      }
    }
    return DynamicLibrary.open('libsqlite3.so');
  });
}
