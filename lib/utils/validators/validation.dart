
class CValidators{

  static String? validateEmptyText(String? fieldname, String? value){
    if(value == null || value.isEmpty){
      return "$fieldname is required";
    }

    return null;
  }

  static String? validateEmail(String? value){
    if(value == null || value.isEmpty){
      return "Email is required";
    }

    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

    if(!emailRegExp.hasMatch(value)){
      return "Invalid email address";
    }

    return null;

  }

  static String? validatePassword(String? value){
    if(value == null || value.isEmpty){
      return "Password is required";
    }

    if(value.length < 6){
      return "Password must be at least 6 characters long";
    }

    if(!value.contains(RegExp(r'[A-Z]'))){
      return "Password must contain at least 1 uppercase letter";
    }

    if(!value.contains(RegExp(r'[0-9]'))){
      return "Password must contain at least 1 number";
    }

    if(!value.contains(RegExp(r'[!@#$%^&*().?":{}|<>]'))){
      return "Password must contain at least 1 special container";
    }

    return null;

  }

  static String? validatePhoneNumber(String? value){
    if(value == null || value.isEmpty){
      return "Phone number is required";
    }

    final phoneRegExp = RegExp(r'^\d{10}$');

    if(!phoneRegExp.hasMatch(value)){
      return "Invalid phone number";
    }

    return null;

  }

  static String? validateAge(String? value){
    if(value == null || value.isEmpty){
      return "Age is required";
    }

    final ageRegExp = RegExp(r'^\d{2}$');

    if(!ageRegExp.hasMatch(value)){
      return "Invalid phone number";
    }

    return null;

  }

}