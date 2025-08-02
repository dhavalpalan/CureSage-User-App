import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:curesage/features/main/screens/reviews/widgets/progress_indicator_rating.dart';
import 'package:flutter/material.dart';

class OverallRating extends StatelessWidget {
  const OverallRating({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('Reviews').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No ratings available."));
        }

        final reviews = snapshot.data!.docs;
        int totalReviews = reviews.length;
        double totalRating = 0;
        List<int> ratingDistribution = [0, 0, 0, 0, 0]; // Index 0 for 5★, index 4 for 1★

        for (var doc in reviews) {
          int rating = (doc['rating'] ?? 0).toInt();
          totalRating += rating;
          if (rating >= 1 && rating <= 5) {
            ratingDistribution[5 - rating]++; // Store in reverse order (5-star first)
          }
        }

        double averageRating = totalRating / totalReviews;

        return Row(
          children: [
            Expanded(
              flex: 3,
              child: Text(
                averageRating.toStringAsFixed(1),
                style: Theme.of(context).textTheme.displayLarge,
              ),
            ),
            Expanded(
              flex: 7,
              child: Column(
                children: List.generate(5, (index) {
                  return RatingsBar(
                    text: '${5 - index}',
                    value: totalReviews == 0
                        ? 0
                        : ratingDistribution[index] / totalReviews,
                  );
                }),
              ),
            ),
          ],
        );
      },
    );
  }
}
