import 'dart:convert';
import 'package:crypto/crypto.dart';

String hashPin({required String uid, required String pin}) {
  // Salt with uid so the same PIN on different accounts doesn't share hash.
  final bytes = utf8.encode('$uid::$pin');
  return sha256.convert(bytes).toString();
}
