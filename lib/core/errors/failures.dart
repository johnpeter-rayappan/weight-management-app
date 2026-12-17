/// Typed failures so the presentation layer can react without parsing
/// exception messages. Kept intentionally small (YAGNI) — extend as needed.
sealed class Failure {
  const Failure(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Local storage read/write problem (corrupt JSON, platform error, ...).
final class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

/// Imported data did not match the expected export format.
final class ImportFailure extends Failure {
  const ImportFailure(super.message);
}

/// User input failed validation.
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
