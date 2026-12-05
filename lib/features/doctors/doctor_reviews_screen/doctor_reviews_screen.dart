import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/prefs_manager/prefs_manager.dart';
import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../models/doctor_model.dart';
import 'widgets/write_review_sheet.dart';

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
    final result = await showModalBottomSheet<({int rating, String comment})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorsManager.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      builder: (_) => WriteReviewSheet(
        doctorName: widget.doctor.name,
        initialRating: _selectedStars,
      ),
    );

    if (result == null || !mounted) return;

    final reviewerName = PrefsManager.getFullName()?.trim().isNotEmpty == true
        ? PrefsManager.getFullName()!.trim()
        : 'Parent';
    final text = result.comment.isEmpty
        ? 'Rated ${result.rating} stars.'
        : result.comment;

    setState(() {
      _selectedStars = result.rating;
      _reviews.insert(
        0,
        DoctorReviewModel(
          reviewerName: reviewerName,
          reviewerAvatar: AssetsManager.assetFromAvatarId(
            PrefsManager.getChildAvatarId(),
          ),
          date: 'Just now',
          rating: result.rating.toDouble(),
          comment: text,
          likesCount: 0,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.white,
      body: SafeArea(
        child: Column(
          children: [

            Padding(
              padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 12.h),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.maybePop(context),
                    borderRadius: BorderRadius.circular(20.r),
                    child: Container(
                      width: 38.r,
                      height: 38.r,
                      decoration: BoxDecoration(
                        color: ColorsManager.figmaReviewSurface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: ColorsManager.figmaSkySurface,
                        ),
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: ColorsManager.figmaNavy,
                        size: 18.r,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            StringsManager.doctorRatingsTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ColorsManager.figmaNavy,
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Icon(
                          Icons.star_border,
                          color: const Color(0xFFCDD032),
                          size: 24.r,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 38.r),
                ],
              ),
            ),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 6.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(3.r),
                              decoration: BoxDecoration(
                                color: ColorsManager.figmaReviewSurface,
                                borderRadius: BorderRadius.circular(14.r),
                                border: Border.all(
                                  color: ColorsManager.figmaBlue,
                                  width: 1.5,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(11.r),
                                child: Image.asset(
                                  widget.doctor.avatarAsset,
                                  width: 44.r,
                                  height: 44.r,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Text(
                                widget.doctor.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: ColorsManager.figmaNavy,
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.w900,
                                  height: 1.15,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          'Top-rated doctor\nthis week',
                          style: TextStyle(
                            color: ColorsManager.figmaNavy,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.w),

                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: List.generate(
                            5,
                            (i) => Icon(
                              Icons.star_border_rounded,
                              color: const Color(0xFF4CAF50),
                              size: 24.r,
                            ),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        SizedBox(
                          width: double.infinity,
                          height: 36.h,
                          child: OutlinedButton(
                            onPressed: _openWriteReviewSheet,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: ColorsManager.white,
                              side: const BorderSide(
                                color: ColorsManager.figmaSkySurface,
                                width: 1.4,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(31.r),
                              ),
                              padding: EdgeInsets.symmetric(horizontal: 10.w),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  StringsManager.writeReview,
                                  style: TextStyle(
                                    color: ColorsManager.figmaBlue,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(width: 5.w),
                                Icon(
                                  Icons.edit_rounded,
                                  size: 15.r,
                                  color: ColorsManager.figmaBlue,
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        SizedBox(
                          width: double.infinity,
                          height: 38.h,
                          child: FilledButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Message feature for ${widget.doctor.name} coming soon',
                                  ),
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: ColorsManager.figmaNavy,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(37.r),
                              ),
                              padding: EdgeInsets.symmetric(horizontal: 10.w),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  StringsManager.sendMessage,
                                  style: TextStyle(
                                    color: ColorsManager.white,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(width: 6.w),
                                Icon(
                                  Icons.send_rounded,
                                  size: 15.r,
                                  color: ColorsManager.figmaSkySurface,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
              child: const Divider(
                color: ColorsManager.figmaSkySurface,
                thickness: 1.2,
              ),
            ),

            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(18.w, 4.h, 18.w, 16.h),
                itemCount: _reviews.length,
                separatorBuilder: (_, _) => Padding(
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                  child: const Divider(
                    color: ColorsManager.figmaIceBlue,
                    thickness: 1.2,
                  ),
                ),
                itemBuilder: (context, index) {
                  final review = _reviews[index];
                  final isLiked = _likedIndices.contains(index);
                  final likes = review.likesCount + (isLiked ? 1 : 0);

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  review.date,
                                  style: TextStyle(
                                    color: ColorsManager.figmaNavy,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  review.reviewerName,
                                  style: TextStyle(
                                    color: ColorsManager.figmaNavy,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 4.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: List.generate(
                                5,
                                (i) => Icon(
                                  i < review.rating.round()
                                      ? Icons.star_rounded
                                      : Icons.star_border_rounded,
                                  color: const Color(0xFFFFB300),
                                  size: 16.r,
                                ),
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                review.comment,
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  color: ColorsManager.figmaTeal,
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  height: 1.35,
                                ),
                              ),
                            ),
                            SizedBox(height: 8.h),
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
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 5.h,
                                ),
                                decoration: BoxDecoration(
                                  color: ColorsManager.figmaReviewSurface,
                                  borderRadius: BorderRadius.circular(14.r),
                                  border: Border.all(
                                    color: isLiked
                                        ? ColorsManager.figmaBlue
                                        : ColorsManager.figmaSkySurface,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '$likes Likes',
                                      style: TextStyle(
                                        color: ColorsManager.figmaBlue,
                                        fontSize: 11.5.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(width: 5.w),
                                    Icon(
                                      isLiked
                                          ? Icons.thumb_up_rounded
                                          : Icons.thumb_up_outlined,
                                      size: 14.r,
                                      color: ColorsManager.figmaBlue,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 12.w),
                      CircleAvatar(
                        radius: 30.r,
                        backgroundColor: ColorsManager.figmaReviewSurface,
                        backgroundImage: AssetImage(review.reviewerAvatar),
                      ),
                    ],
                  );
                },
              ),
            ),

            Padding(
              padding: EdgeInsets.fromLTRB(36.w, 8.h, 36.w, 18.h),
              child: SizedBox(
                width: double.infinity,
                height: 44.h,
                child: FilledButton.icon(
                  onPressed: () => Navigator.maybePop(context),
                  icon: Icon(Icons.chevron_left_rounded, size: 22.r),
                  label: Text(
                    StringsManager.returnToDoctorProfile,
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 14.sp),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: ColorsManager.figmaNavy,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(37.r),
                    ),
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
