import 'dart:convert';
import 'dart:typed_data';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureHiveService {
  static final SecureHiveService _instance = SecureHiveService._internal();
  factory SecureHiveService() => _instance;
  SecureHiveService._internal();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  bool _initialized = false;
  static const _keyName = 'hive_encryption_key';

  Future<void> init() async {
    if (!_initialized) {
      await Hive.initFlutter();
      _initialized = true;
    }
  }

  Future<Box> openSecureBox(String boxName) async {
    await init();
    final key = await _getEncryptionKey();

    return await Hive.openBox(boxName, encryptionCipher: HiveAesCipher(key));
  }

  Future<Uint8List> _getEncryptionKey() async {
    String? existingKey = await _secureStorage.read(key: _keyName);

    if (existingKey != null) {
      return base64Url.decode(existingKey);
    }

    final key = Hive.generateSecureKey();
    await _secureStorage.write(key: _keyName, value: base64UrlEncode(key));

    return Uint8List.fromList(key);
  }

  Future<void> resetEncryptionKey() async {
    await _secureStorage.delete(key: _keyName);
  }
}
