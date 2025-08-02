import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:curesage/features/personalization/models/patient_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../../../utils/exceptions/firebase_auth_exceptions.dart';
import '../../../../utils/exceptions/firebase_exceptions.dart';

class PatientRepository extends GetxController{
  static PatientRepository get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> savePatientRecord(PatientModel patient) async{
    try {
      await _db.collection("Patients").doc(patient.id).set(patient.toJson());
    } on FirebaseAuthException catch (e) {
      throw CFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw CFirebaseException(e.code).message;
    } catch (e) {
      throw "Something went wrong. Please try again later.";
    }
  }

  // Future<PatientModel> fetchPatientDetails() async{
  //   try {
  //     final documentSnapshot = await _db.collection("Patients").doc(AuthenticationRepository.instance.authUser?.uid).get();
  //     if(documentSnapshot.exists){
  //       return PatientModel.fromSnapshot(documentSnapshot);
  //     }
  //     else{
  //       return PatientModel.empty();
  //     }
  //   } on FirebaseAuthException catch (e) {
  //     throw CFirebaseAuthException(e.code).message;
  //   } on FirebaseException catch (e) {
  //     throw CFirebaseException(e.code).message;
  //   } catch (e) {
  //     throw "Something went wrong. Please try again later.";
  //   }
  // }

}
