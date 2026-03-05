class ValidationService {
  static bool isValidUsername(String username) {
    if (username.isEmpty) return false;
    if (username.length < 3) return false;
    if (username.length > 20) return false;
    return RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(username);
  }

  static bool isValidPassword(String password) {
    if (password.isEmpty) return false;
    if (password.length < 6) return false;
    return true;
  }

  static bool isValidEmail(String email) {
    if (email.isEmpty) return false;
    return RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email);
  }

  static String getPasswordError(String password) {
    if (password.isEmpty) return 'Mật khẩu không được để trống';
    if (password.length < 6) return 'Mật khẩu phải có ít nhất 6 ký tự';
    return '';
  }

  static String getUsernameError(String username) {
    if (username.isEmpty) return 'Tên người dùng không được để trống';
    if (username.length < 3) return 'Tên người dùng phải có ít nhất 3 ký tự';
    if (username.length > 20) return 'Tên người dùng không được vượt quá 20 ký tự';
    if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(username)) {
      return 'Tên người dùng chỉ chứa chữ cái, số, gạch ngang và gạch dưới';
    }
    return '';
  }

  static String getEmailError(String email) {
    if (email.isEmpty) return 'Email không được để trống';
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email)) {
      return 'Email không hợp lệ';
    }
    return '';
  }
}