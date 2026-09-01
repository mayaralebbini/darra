import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'secure_storage_service.dart';

final Provider<SecureStorageService> secureStorageProvider =
    Provider<SecureStorageService>((Ref ref) {
      return FlutterSecureStorageService();
    });
