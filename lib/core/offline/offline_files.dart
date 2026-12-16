/// Saving lesson videos on the device. Real on Android and iOS; on the web
/// every call reports that downloads aren't available.
library;

export 'offline_files_stub.dart' if (dart.library.io) 'offline_files_io.dart';
