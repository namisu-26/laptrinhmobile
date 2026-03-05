// Conditional import to pick correct initializer for platform
// ignore: unused_import
import 'sqflite_init_io.dart' if (dart.library.html) 'sqflite_init_web.dart';
