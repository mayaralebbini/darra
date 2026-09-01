class LoginRequest {
  const LoginRequest({
    required this.identifier,
    required this.password,
    required this.rememberMe,
  });

  final String identifier;
  final String password;
  final bool rememberMe;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'identifier': identifier.trim(),
      'password': password,
      'rememberMe': rememberMe,
    };
  }
}

class RegisterRequest {
  const RegisterRequest({
    required this.fullName,
    required this.username,
    required this.mobileNumber,
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.termsAccepted,
    required this.termsVersion,
  });

  final String fullName;
  final String username;
  final String mobileNumber;
  final String email;
  final String password;
  final String confirmPassword;
  final bool termsAccepted;
  final String termsVersion;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'fullName': fullName.trim(),
      'username': username.trim().toLowerCase(),
      'mobileNumber': mobileNumber.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      'confirmPassword': confirmPassword,
      'termsAccepted': termsAccepted,
      'termsVersion': termsVersion.trim(),
    };
  }
}
