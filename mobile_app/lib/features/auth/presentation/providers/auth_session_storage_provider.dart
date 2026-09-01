import 'package:darra_app/features/auth/data/auth_session_storage.dart';
import 'package:darra_app/core/storage/secure_storage_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<AuthSessionStorage> authSessionStorageProvider =
    Provider<AuthSessionStorage>((Ref ref) {
      return AuthSessionStorage(ref.watch(secureStorageProvider));
    });
