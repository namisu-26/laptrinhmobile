// ignore: depend_on_referenced_packages
import 'package:uuid/uuid.dart';
// ignore: unused_import
import '../models/user.dart';
import 'secure_storage_service.dart';
import 'database_service.dart';
import 'validation_service.dart';

const uuid = Uuid();

class AuthService {
  static final DatabaseServiceImpl _db = DatabaseServiceImpl();

  static Future<String?> register(
    String username,
    String email,
    String password,
  ) async {
    // Validate inputs
    if (!ValidationService.isValidUsername(username)) {
      return 'invalid_username';
    }
    if (!ValidationService.isValidEmail(email)) {
      return 'invalid_email';
    }
    if (!ValidationService.isValidPassword(password)) {
      return 'invalid_password';
    }

    // Check if username exists
    final existingUser = await _db.getUserByUsername(username);
    if (existingUser != null) {
      return 'username_exists';
    }

    // Hash password (simple hash for MVP - in production use bcrypt)
    final passwordHash = _hashPassword(password);

    // Create user
    final user = await _db.createUser(username, email, passwordHash);
    if (user == null) {
      return 'registration_failed';
    }

    // Save auth token
    final token = uuid.v4();
    await SecureStorageService.saveAuthToken(token);
    await SecureStorageService.saveUserId(user.id);
    await SecureStorageService.saveUsername(user.username);
    await SecureStorageService.saveEmail(user.email);

    return null; // null means success
  }

  static Future<String?> login(String username, String password) async {
    if (username.isEmpty || password.isEmpty) {
      return 'invalid_credentials';
    }

    final user = await _db.getUserByUsername(username);
    if (user == null) {
      return 'invalid_credentials';
    }

    final passwordHash = _hashPassword(password);
    if (user.passwordHash != passwordHash) {
      return 'invalid_credentials';
    }

    // Save auth token
    final token = uuid.v4();
    await SecureStorageService.saveAuthToken(token);
    await SecureStorageService.saveUserId(user.id);
    await SecureStorageService.saveUsername(user.username);
    await SecureStorageService.saveEmail(user.email);

    return null; // null means success
  }

  static Future<bool> isLoggedIn() async {
    final token = await SecureStorageService.getAuthToken();
    return token != null && token.isNotEmpty;
  }

  static Future<String?> getCurrentUserId() async {
    return SecureStorageService.getUserId();
  }

  static Future<String?> getCurrentUsername() async {
    return SecureStorageService.getUsername();
  }

  static Future<void> logout() async {
    await SecureStorageService.clearAll();
  }

  static Future<void> saveDefaultUser(String userId) async {
    // Save default user info to secure storage
    await SecureStorageService.saveAuthToken('default_user_token');
    await SecureStorageService.saveUserId(userId);
    await SecureStorageService.saveUsername('demo_user');
    await SecureStorageService.saveEmail('demo@example.com');
  }

  static String _hashPassword(String password) {
    // Simple hash for MVP - in production, use a proper hashing library like bcrypt
    return password.hashCode.toString();
  }
}
