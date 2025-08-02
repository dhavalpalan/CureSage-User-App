class CFirebaseAuthException implements Exception{
  final String code;

  CFirebaseAuthException(this.code);

  String get message{
    switch(code){
      case 'email-already-in-use':
        return "The email address is already registered. Please use a different email";
      case 'invalid-email':
        return "The email address provided is invalid. Please provide a valid email";
      case 'weak-password':
        return "The password is too weak. Please use a stronger password";
      case 'user-disabled':
        return "The user has been disabled. Please contact user support for assistance";
      case 'user-not-found':
        return "Invalid login details. User not found";
      case 'wrong-password':
        return "Invalid password. Please check your password & try again";
      case 'invalid-verification-code':
        return "Invalid verification code. Please enter a valid code";
      case 'invalid-verification-id':
        return "Invalid verification ID. Please request a new verification code";
      case 'quota-exceeded':
        return "Quota exceeded. Please try again later.";
      case 'email-already-exists':
        return "The email address already exists. Please use a different email";
      case 'provider-already-linked':
        return "The account is already linked with a different provider.";
      default:
        return "An unknown error occurred. Please try again.";
    }
  }
}