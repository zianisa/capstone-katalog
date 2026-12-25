class AuthService {
  static String? currentUserEmail;

  static Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 300));
    currentUserEmail = email.trim();
    return true;
  }

  static Future<bool> register(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 300));
    currentUserEmail = email.trim();
    return true;
  }

  static void logout() {
    currentUserEmail = null;
  }
}
