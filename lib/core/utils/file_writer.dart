/// Writes [contents] to a temporary file and returns its path.
/// Returns null on web, where there is no filesystem access — callers
/// fall back to sharing the raw text.
export 'file_writer_stub.dart'
    if (dart.library.io) 'file_writer_io.dart';
