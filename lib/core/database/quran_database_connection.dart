export 'quran_database_connection_native.dart'
    if (dart.library.js_interop) 'quran_database_connection_web.dart'
    if (dart.library.html) 'quran_database_connection_web.dart';
