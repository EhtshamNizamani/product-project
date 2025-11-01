class ValidationService {
  /// Validate Email
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Email is required";
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return "Enter a valid email";
    }
    return null;
  }

  /// Validate Password
  static String? password(String? value, {int minLength = 8}) {
    if (value == null || value.isEmpty) {
      return "Password is required";
    }
    if (value.length < minLength) {
      return "Password must be at least $minLength characters";
    }
    // Optional: Strong password rules
    // final regex = RegExp(r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[@$!%*?&]).+$');
    // if (!regex.hasMatch(value)) {
    //   return "Password must contain upper, lower, number & special char";
    // }
    return null;
  }

  /// Confirm Password
  static String? confirmPassword(String? value, String? originalPassword) {
    if (value == null || value.isEmpty) {
      return "Confirm password is required";
    }
    if (value != originalPassword) {
      return "Passwords do not match";
    }
    return null;
  }

  /// Validate Name
  static String? name(String? value, {int minLength = 2}) {
    if (value == null || value.trim().isEmpty) {
      return "Name is required";
    }
    if (value.trim().length < minLength) {
      return "Name must be at least $minLength characters";
    }
    return null;
  }

  /// Validate Phone
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Phone number is required";
    }
    final regex = RegExp(r'^\+?[0-9]{7,15}$');
    if (!regex.hasMatch(value.trim())) {
      return "Enter a valid phone number";
    }
    return null;
  }

  /// Validate OTP
  static String? otp(String? value, {int length = 7}) {
    if (value == null || value.isEmpty) {
      return "OTP is required";
    }
    if (value.length != length) {
      return "OTP must be $length digits";
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
      return "OTP must contain only digits";
    }
    return null;
  }

  static bool isPasswordStrong(String password) {
    final hasMinLength = password.length >= 8;
    final hasNumber = RegExp(r'[0-9]').hasMatch(password);
    final hasSymbol = RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password);
    return hasMinLength && hasNumber && hasSymbol;
  }


  /// Generic Required Field
  static String? requiredField(String? value, {String fieldName = "Field"}) {
    if (value == null || value.trim().isEmpty) {
      return "$fieldName is required";
    }
    return null;
  }
}
