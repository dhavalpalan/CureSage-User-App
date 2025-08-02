import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:curesage/utils/formatters/formatter.dart';

class PatientModel {
  final String id;
  String firstname;
  String lastname;
  String phoneNumber;
  String age;
  String? gender;

  PatientModel({
    required this.id,
    required this.firstname,
    required this.lastname,
    required this.phoneNumber,
    required this.age,
    required this.gender,
  });

  String get fullName => '$firstname $lastname';

  String get formattedPhoneNumber => CFormatter.formatPhoneNumber(phoneNumber);

  static List<String> nameParts(fullName) => fullName.split(" ");



  static PatientModel empty() =>
      PatientModel(id: '',
          firstname: '',
          lastname: '',
          phoneNumber: '',
          age: '',
          gender: '',
      );

  Map<String, dynamic> toJson() {
    return {
      'FirstName': firstname,
      'LastName': lastname,
      'PhoneNumber': phoneNumber,
      'Age': age,
      'Gender': gender,
    };
  }

  factory PatientModel.fromSnapshot(
      DocumentSnapshot<Map<String, dynamic>> document){
    if (document.data() != null) {
      final data = document.data();
      return PatientModel(id: document.id,
          firstname: data?['FirstName']??'',
          lastname: data?['LastName']??'',
          phoneNumber: data?['PhoneNumber']??'Not Specified',
          age: data?['Age']??'Not Specified',
          gender: data?['Gender']??'Not Specified',
      );
    }
    else {
      throw Exception('Document data is null');
    }
  }
}