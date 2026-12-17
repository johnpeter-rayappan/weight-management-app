/// Generates locally-unique IDs without a uuid dependency.
/// Microsecond timestamp + monotonic counter is collision-safe for a
/// single-device, single-user local store.
abstract final class IdGenerator {
  static int _counter = 0;

  static String next() {
    _counter++;
    return '${DateTime.now().microsecondsSinceEpoch}-$_counter';
  }
}
