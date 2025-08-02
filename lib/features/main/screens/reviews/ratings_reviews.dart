import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:curesage/common/widgets/appbar/appbar.dart';
import 'package:curesage/common/widgets/ratings/rating_indicator.dart';
import 'package:curesage/features/main/screens/reviews/widgets/user_review_card.dart';
import 'package:curesage/features/main/screens/reviews/widgets/rating_progress_indicator.dart';

import '../../controllers/reviews/review_controller.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ReviewController reviewController = Get.put(ReviewController());
    final TextEditingController reviewTextController = TextEditingController();

    return Scaffold(
      appBar: CAppBar(title: Text("Ratings & Reviews")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Ratings & Reviews from certified patients"),
            const SizedBox(height: 16),
            OverallRating(),
            CRatingBarIndicator(rating: 4.5),
            const SizedBox(height: 16),

            Obx(() {
              if (reviewController.hasSubmittedReview.value) {
                return const SizedBox(); // Hide textbox and button
              }
              return Column(
                children: [
                  RatingBar.builder(
                    initialRating: reviewController.selectedRating.value,
                    minRating: 1,
                    direction: Axis.horizontal,
                    allowHalfRating: false,
                    itemCount: 5,
                    itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                    itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber),
                    onRatingUpdate: (rating) {
                      reviewController.selectedRating.value = rating;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: reviewTextController,
                    decoration: InputDecoration(
                      labelText: "Write your review",
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        reviewController.submitReview(reviewTextController.text, reviewController.selectedRating.value);
                      },
                      child: Text("Submit Review"),
                    ),
                  ),
                ],
              );
            }),


            const SizedBox(height: 16),
            const UserReviewCard(), // Reviews dynamically update
          ],
        ),
      ),
    );
  }
}
