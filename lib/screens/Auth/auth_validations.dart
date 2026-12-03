class AuthValidation {
  String? validateFullName(String value) {
    if (value.isEmpty) {
      return 'Full Name is required';
    }
    if (value.length < 2) {
      return 'Full Name should be at least 2 characters long';
    }
    if (value.length > 50) {
      return 'Full Name should not exceed 50 characters';
    }
    return null;
  }

  String? errValidateMobileNo(String value) {
    if (value.isEmpty && value.length != 10) {
      return 'Mobile Number is required';
    }
    if (value.length != 10) {
      return 'Mobile number should be 10 digits';
    }
    return null;
  }

  String? errValidateReferCode(String value) {
    if (value.isEmpty) {
      return 'Referral Code is required';
    }
    return null;
  }

  String? errValidatePassword(String value) {
    if (value.isEmpty) {
      return 'Password is required';
    } else if (value.length < 8) {
      return 'Password must be at least 8 characters';
    } else if (value.length > 20) {
      return 'Password must not exceed 20 characters';
    } else if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    } else if (!RegExp(r'[!@#\$&*~_^\-+=\[\]{}:;,.<>?/\\|]').hasMatch(value)) {
      return 'Password must contain at least one special character';
    }
    return null;
  }

  String? errValidatePasswordForLogin(String value) {
    if (value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (value.length > 20) {
      return 'Password must not exceed 20 characters';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!RegExp(r'[!@#\$&*~_^\-+=\[\]{}:;,.<>?/\\|]').hasMatch(value)) {
      return 'Password must contain at least one special character';
    }
    return null;
  }

  String? errValidateOTP(String value) {
    if (value.isEmpty) {
      return 'OTP is required';
    }
    return null;
  }

  bool containsLetter(String value) {
    return RegExp(r'[a-zA-Z]').hasMatch(value);
  }

  bool containsNumber(String value) {
    return RegExp(r'[0-9]').hasMatch(value);
  }

  bool containsSymbol(String value) {
    return RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(value);
  }
}
