/// Bilingual (English & Tamil) form validation helpers for Savevia auth screens.
abstract final class FormValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _mobileRegex = RegExp(r'^[6-9]\d{9}$');
  static final RegExp _hasLetter = RegExp(r'[A-Za-z]');
  static final RegExp _hasDigit = RegExp(r'\d');

  static String? validateName(String? value, bool isTamil) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return isTamil ? 'முழு பெயரை உள்ளிடவும்' : 'Please enter your full name';
    }
    if (text.length < 2) {
      return isTamil
          ? 'பெயர் குறைந்தது 2 எழுத்துகள் இருக்க வேண்டும்'
          : 'Name must be at least 2 characters';
    }
    return null;
  }

  static String? validateEmailOrMobile(String? value, bool isTamil) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return isTamil
          ? 'மின்னஞ்சல் அல்லது 10 இலக்க கைபேசி எண்ணை உள்ளிடவும்'
          : 'Enter your email or 10-digit mobile number';
    }
    if (_emailRegex.hasMatch(text) || _mobileRegex.hasMatch(text)) {
      return null;
    }
    return isTamil
        ? 'சரியான மின்னஞ்சல் அல்லது 10 இலக்க கைபேசி எண்ணை உள்ளிடவும்'
        : 'Enter a valid email address or 10-digit mobile number';
  }

  static String? validatePassword(String? value, bool isTamil) {
    final text = value ?? '';
    if (text.isEmpty) {
      return isTamil ? 'கடவுச்சொல்லை உள்ளிடவும்' : 'Please enter a password';
    }
    if (text.length < 8) {
      return isTamil
          ? 'கடவுச்சொல் குறைந்தது 8 எழுத்துகள் இருக்க வேண்டும்'
          : 'Password must be at least 8 characters';
    }
    if (!_hasLetter.hasMatch(text) || !_hasDigit.hasMatch(text)) {
      return isTamil
          ? 'குறைந்தது ஒரு எழுத்தும் ஒரு எண்ணும் இருக்க வேண்டும்'
          : 'Include at least one letter and one number';
    }
    return null;
  }

  static String? validateConfirmPassword(
    String? value,
    String original,
    bool isTamil,
  ) {
    final text = value ?? '';
    if (text.isEmpty) {
      return isTamil
          ? 'கடவுச்சொல்லை உறுதிப்படுத்தவும்'
          : 'Please confirm your password';
    }
    if (text != original) {
      return isTamil
          ? 'கடவுச்சொற்கள் பொருந்தவில்லை'
          : 'Passwords do not match';
    }
    return null;
  }

  static String? validateOtp(String? value, bool isTamil) {
    final text = value?.trim() ?? '';
    if (!RegExp(r'^\d{6}$').hasMatch(text)) {
      return isTamil
          ? '6 இலக்க OTP குறியீட்டை உள்ளிடவும்'
          : 'Enter the 6-digit verification code';
    }
    return null;
  }

  /// Returns password strength from 0.0 to 1.0 for UI indicator bars.
  static double passwordStrength(String password) {
    if (password.isEmpty) return 0;
    var score = 0.0;
    if (password.length >= 6) score += 0.25;
    if (password.length >= 8) score += 0.25;
    if (_hasLetter.hasMatch(password) && _hasDigit.hasMatch(password)) {
      score += 0.25;
    }
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(password) ||
        password.length >= 12) {
      score += 0.25;
    }
    return score.clamp(0.0, 1.0);
  }
}
