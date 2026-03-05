import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void initializeSqflite() {
  try {
    sqfliteFfiInit();
  } catch (e) {
    // ignore
  }
}
