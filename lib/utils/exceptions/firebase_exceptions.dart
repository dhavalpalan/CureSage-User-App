class CFirebaseException implements Exception{
  final String code;

  CFirebaseException(this.code);

  String get message{
    switch(code){
      case 'unknown':
        return 'An unknown error occurred. Please try again.';
      case 'invalid-custom-token':
        return 'The token format is incorrect. Please check your custom token';
      case 'custom-token-mismatch':
        return 'The custom token corresponds to a different audience.';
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
      case 'provider-already-linked':
        return "The account is already linked with a different provider.";
      case 'captcha-check-failed':
        return "The reCAPTCHA response is invalid. Please enter a valid code";
      case 'app-not-authorized':
        return "The app is not authorized to use Firebase authentication with the provided API key.";
      case 'keychain-error':
        return "A keychain error occurred. Please check keychain & try again.";
      case 'internal-error':
        return "An internal authentication error occurred. Please try again later.";
      default:
        return "An unknown error occurred. Please try again.";
    }
  }
}