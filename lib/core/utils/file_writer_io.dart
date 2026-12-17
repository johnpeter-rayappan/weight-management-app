import 'dart:io' show File;

import 'package:path_provider/path_provider.dart';

/// Native implementation: writes into the OS temp directory.
Future<String?> writeTempFile(String name, String contents) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$name');
  await file.writeAsString(contents);
  return file.path;
}
