import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class ReviewController extends GetxController {
  var hasSubmittedReview = false.obs;
  var selectedRating = 4.0.obs; // Default rating

  @override
  void onInit() {
    super.onInit();
    checkIfUserHasReview();
  }

  Future<void> submitReview(String reviewText, double rating) async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      String userId = FirebaseAuth.instance.currentUser!.uid;
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('Users') // Ensure your collection name is correct
          .doc(user?.uid)
          .get();

      String username = userDoc.exists ? (userDoc['Username'] ?? 'Anonymous') : 'Anonymous';
      print("Username is: $username");
      if (user == null) {
        print("Error: User not logged in");
        return;
      }

      if (reviewText.isEmpty) {
        print("Error: Review text is empty");
        return;
      }

      // Firestore document structure
      Map<String, dynamic> reviewData = {
        'userId': userId,
        'username': username,
        'rating': rating,
        'reviewText': reviewText,
        'date': DateTime.now().toLocal().toString().split(' ')[0],
        'timestamp': FieldValue.serverTimestamp(),
      };

      // Store in Firestore
      await FirebaseFirestore.instance.collection('Reviews').add(reviewData);

      print("Review successfully saved to Firestore!");

      // Hide input fields after submitting
      hasSubmittedReview.value = true;
      selectedRating.value = 0.0; // Reset rating
      await _updateOverallRating();
    } catch (e) {
      print("Firestore Error: $e");
    }
  }

  void checkIfUserHasReview() async {
    String userId = FirebaseAuth.instance.currentUser!.uid;
    var reviewDoc = await FirebaseFirestore.instance
        .collection('Reviews')
        .where('userId', isEqualTo: userId)
        .get();

    if (reviewDoc.docs.isNotEmpty) {
      hasSubmittedReview.value = true; // User has already submitted a review
    }else{
      hasSubmittedReview.value = false;
    }
  }

  Future<void> _updateOverallRating() async {
    var ratingsSnapshot = await FirebaseFirestore.instance.collection('Reviews').get();

    if (ratingsSnapshot.docs.isEmpty) return;

    double totalRating = 0;
    int totalReviews = ratingsSnapshot.docs.length;
    List<int> ratingDistribution = [0, 0, 0, 0, 0];

    for (var doc in ratingsSnapshot.docs) {
      int rating = doc['rating'];
      totalRating += rating;
      ratingDistribution[5 - rating]++;
    }

    double averageRating = totalRating / totalReviews;

    // Store overall ratings data in Firestore
    await FirebaseFirestore.instance.collection('OverallRatings').doc('summary').set({
      'averageRating': averageRating,
      'ratingsCount': totalReviews,
      'ratingDistribution': ratingDistribution,
    });
  }

}
