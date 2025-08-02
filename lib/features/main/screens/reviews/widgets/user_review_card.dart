import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:curesage/common/widgets/ratings/rating_indicator.dart';
import 'package:curesage/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:readmore/readmore.dart';
import '../../../../../utils/constants/image_strings.dart';

class UserReviewCard extends StatelessWidget {
  const UserReviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    final darkMode = CHelperfunctions.isDarkMode(context);
    final String? currentUserId = FirebaseAuth.instance.currentUser?.uid; // Get logged-in user ID

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('Reviews')
          .orderBy('timestamp', descending: true) // Sort latest reviews first
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No reviews yet."));
        }

        return Column(
          children: snapshot.data!.docs.map((doc) {
            Map<String, dynamic> review = doc.data() as Map<String, dynamic>;
            String reviewUserId = review['userId'] ?? '';

            return Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          backgroundImage: AssetImage(CImages.user),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          review['username'] ?? "Anonymous",
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),

                    // Show delete button only for logged-in user
                    if (reviewUserId == currentUserId)
                      IconButton(
                        onPressed: () => _showDeleteDialog(context, doc.id),
                        icon: const Icon(Icons.more_vert),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    CRatingBarIndicator(rating: (review['rating'] ?? 0).toDouble()),
                    const SizedBox(width: 16),
                    Text(
                      review['date'] ?? "Unknown Date",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ReadMoreText(
                  review['reviewText'] ?? "No review text available.",
                  trimLines: 1,
                  trimMode: TrimMode.Line,
                  trimExpandedText: "show less",
                  trimCollapsedText: "show more",
                  moreStyle: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xff3677fe)),
                  lessStyle: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xff3677fe)),
                ),
                const SizedBox(height: 32),
              ],
            );
          }).toList(),
        );
      },
    );
  }

  /// Show Delete Confirmation Dialog
  void _showDeleteDialog(BuildContext context, String reviewId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Review?"),
        content: const Text("Are you sure you want to delete your review?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Close dialog
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('Reviews').doc(reviewId).delete();
              Navigator.pop(context); // Close dialog after deletion
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
