import 'package:flutter/material.dart';

import '../../../core/prefs_manager/prefs_manager.dart';
import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../models/doctor_model.dart';

class DoctorReviewsScreen extends StatefulWidget {
  const DoctorReviewsScreen({super.key, required this.doctor});

  final DoctorModel doctor;

  @override
  State<DoctorReviewsScreen> createState() => _DoctorReviewsScreenState();
}

class _DoctorReviewsScreenState extends State<DoctorReviewsScreen> {
  late List<DoctorReviewModel> _reviews;
  final Set<int> _likedIndices = {};
  int _selectedStars = 5;

  @override
  void initState() {
    super.initState();
    _reviews = List<DoctorReviewModel>.from(widget.doctor.reviews);
  }

  Future<void> _openWriteReviewSheet() async {
    final controller = TextEditingController();
    int rating = _selectedStars;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorsManager.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${StringsManager.writeReview} - ${widget.doctor.name}',
                style: const TextStyle(
                  color: ColorsManager.navy,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (i) => IconButton(
                    onPressed: () => setSheetState(() => rating = i + 1),
                    icon: Icon(
                      i < rating
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: const Color(0xFFFFB300),
                      size: 32,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: controller,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Share your experience (optional)...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  onPressed: () {
                    final reviewerName =
                        PrefsManager.getFullName()?.trim().isNotEmpty == true
                            ? PrefsManager.getFullName()!.trim()
                            : 'Parent';
                    final text = controller.text.trim().isEmpty
                        ? 'Rated $rating stars.'
                        : controller.text.trim();
                    setState(() {
                      _selectedStars = rating;
                      _reviews.insert(
                        0,
                        DoctorReviewModel(
                          reviewerName: reviewerName,
                          reviewerAvatar: AssetsManager.assetFromAvatarId(
                            PrefsManager.getChildAvatarId(),
                          ),
                          date: 'Just now',
                          rating: rating.toDouble(),
                          comment: text,
                          likesCount: 0,
                        ),
                      );
                    });
                    Navigator.pop(context);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: ColorsManager.navy,
                    shape: const StadiumBorder(),
                  ),
                  child: const Text(
                    'Submit Review',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: ColorsManager.navy,
                      size: 20,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          StringsManager.doctorRatingsTitle,
                          style: TextStyle(
                            color: ColorsManager.navy,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(
                          Icons.star_rounded,
                          color: Color(0xFFFFB300),
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 28),
                ],
              ),
            ),

            // Top Doctor Summary Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: ColorsManager.paleBlue.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: ColorsManager.border.withValues(alpha: 0.5),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: ColorsManager.white,
                          backgroundImage:
                              AssetImage(widget.doctor.avatarAsset),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.doctor.name,
                                style: const TextStyle(
                                  color: ColorsManager.navy,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: List.generate(
                                  5,
                                  (i) => Icon(
                                    i < widget.doctor.rating.round()
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    color: const Color(0xFF4CAF50),
                                    size: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _openWriteReviewSheet,
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: ColorsManager.blue,
                            ),
                            label: const Text(
                              StringsManager.writeReview,
                              style: TextStyle(
                                color: ColorsManager.blue,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: ColorsManager.white,
                              side: const BorderSide(color: ColorsManager.blue),
                              shape: const StadiumBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Message feature for ${widget.doctor.name} coming soon',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.send_rounded, size: 15),
                            label: const Text(
                              StringsManager.sendMessage,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: ColorsManager.navy,
                              shape: const StadiumBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Reviews List
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
                itemCount: _reviews.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final review = _reviews[index];
                  final isLiked = _likedIndices.contains(index);
                  final likes = review.likesCount + (isLiked ? 1 : 0);

                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: ColorsManager.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: ColorsManager.border.withValues(alpha: 0.45),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0D000000),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    review.date,
                                    style: const TextStyle(
                                      color: ColorsManager.muted,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    review.reviewerName,
                                    style: const TextStyle(
                                      color: ColorsManager.navy,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: List.generate(
                                  5,
                                  (i) => Icon(
                                    i < review.rating.round()
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    color: const Color(0xFFFFB300),
                                    size: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                review.comment,
                                style: const TextStyle(
                                  color: ColorsManager.ink,
                                  fontSize: 12,
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: 8),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    if (isLiked) {
                                      _likedIndices.remove(index);
                                    } else {
                                      _likedIndices.add(index);
                                    }
                                  });
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isLiked
                                          ? Icons.thumb_up_rounded
                                          : Icons.thumb_up_outlined,
                                      size: 15,
                                      color: isLiked
                                          ? ColorsManager.blue
                                          : ColorsManager.muted,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '$likes Likes',
                                      style: TextStyle(
                                        color: isLiked
                                            ? ColorsManager.blue
                                            : ColorsManager.muted,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: ColorsManager.paleBlue,
                          backgroundImage: AssetImage(review.reviewerAvatar),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Bottom Return Button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 6, 24, 16),
              child: SizedBox(
                width: double.infinity,
                height: 44,
                child: FilledButton.icon(
                  onPressed: () => Navigator.maybePop(context),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text(
                    StringsManager.returnToDoctorProfile,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: ColorsManager.navy,
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
