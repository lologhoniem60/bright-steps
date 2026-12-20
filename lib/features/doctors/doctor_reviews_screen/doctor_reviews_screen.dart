import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/prefs_manager/prefs_manager.dart';
import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../models/doctor_model.dart';
import '../../kids_profile/kids_profile_service.dart';
import '../doctors_service.dart';
import 'widgets/write_review_sheet.dart';

class DoctorReviewsScreen extends StatefulWidget {
  const DoctorReviewsScreen({
    super.key,
    required this.doctor,
    this.loadFromApi = true,
  });

  final DoctorModel doctor;
  final bool loadFromApi;

  @override
  State<DoctorReviewsScreen> createState() => _DoctorReviewsScreenState();
}

class _DoctorReviewsScreenState extends State<DoctorReviewsScreen> {
  late List<DoctorReviewModel> _reviews;
  final Set<int> _likedIndices = {};
  int _selectedStars = 5;
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<Shadow> get _textShadow => [
        Shadow(
          color: ColorsManager.figmaDropShadow,
          offset: Offset(0, 4.h),
          blurRadius: 4.r,
        ),
      ];

  @override
  void initState() {
    super.initState();
    _reviews = List<DoctorReviewModel>.from(widget.doctor.reviews);
    if (widget.loadFromApi) {
      _loadReviews();
    }
  }

  Future<void> _loadReviews() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await DoctorsService.fetchDoctorReviews(widget.doctor.id);
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result.isSuccess) {
        _reviews = result.reviews;
      } else {
        _errorMessage = result.errorMessage;
      }
    });
  }

  Future<int?> _resolveActiveChildId() async {
    final cached = PrefsManager.getChildId();
    if (cached != null && cached > 0) return cached;

    final parentId = PrefsManager.getParentId();
    if (parentId == null) return null;

    final children = await KidsProfileService.getChildrenByParent(parentId);
    final selected = KidsProfileService.resolveSelectedChild(children);
    return selected?.childId;
  }

  Future<void> _openWriteReviewSheet({int? presetStars}) async {
    if (_isSubmitting) return;
    if (presetStars != null) {
      setState(() => _selectedStars = presetStars);
    }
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

    if (!widget.loadFromApi) {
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
      return;
    }

    setState(() {
      _selectedStars = result.rating;
      _isSubmitting = true;
    });

    final childId = await _resolveActiveChildId();
    if (!mounted) return;

    if (childId == null || childId <= 0) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a child profile before submitting a review.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final submitResult = await DoctorsService.submitDoctorReview(
      doctorId: widget.doctor.id,
      childId: childId,
      rating: result.rating,
      comment: result.comment,
    );
    if (!mounted) return;

    setState(() => _isSubmitting = false);

    if (!submitResult.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            submitResult.errorMessage ?? 'Could not submit your review.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Your review has been submitted!'),
        backgroundColor: Colors.green,
      ),
    );

    await _loadReviews();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(context),
            SizedBox(height: 8.h),
            _buildSummaryBanner(context),
            if (_isSubmitting)
              const LinearProgressIndicator(
                color: ColorsManager.figmaBlue,
                backgroundColor: ColorsManager.figmaBannerSky,
              ),
            SizedBox(height: 10.h),
            Expanded(
              child: RefreshIndicator(
                color: ColorsManager.figmaBlue,
                onRefresh: _loadReviews,
                child: _buildReviewsBody(),
              ),
            ),
            _buildBottomReturnButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewsBody() {
    if (_isLoading && _reviews.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: ColorsManager.figmaBlue),
      );
    }

    if (_errorMessage != null && _reviews.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 60.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 28.w),
            child: Column(
              children: [
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ColorsManager.figmaNavy,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 14.h),
                FilledButton(
                  onPressed: _loadReviews,
                  style: FilledButton.styleFrom(
                    backgroundColor: ColorsManager.figmaNavy,
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (_reviews.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 70.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 28.w),
            child: Text(
              'No reviews yet. Be the first to review ${widget.doctor.name}!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ColorsManager.figmaTeal,
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: 12.h),
      itemCount: _reviews.length,
      separatorBuilder: (_, _) => SizedBox(height: 14.h),
      itemBuilder: (context, index) => _buildReviewCard(index),
    );
  }

  Widget _buildTopHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: ColorsManager.figmaBannerSky,
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            blurRadius: 4.r,
            offset: Offset(0, 3.h),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(18.w, 16.h, 16.w, 16.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Container(
              width: 34.w,
              height: 33.h,
              decoration: BoxDecoration(
                color: ColorsManager.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: ColorsManager.figmaDropShadow,
                    blurRadius: 4.r,
                    offset: Offset(0, 4.h),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: ColorsManager.black,
                size: 16.r,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 10.h),
              child: Text(
                StringsManager.doctorRatingsTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: ColorsManager.figmaNavy,
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w800,
                  shadows: _textShadow,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: 10.h),
            child: Icon(
              Icons.star_border_rounded,
              color: ColorsManager.figmaStarOlive,
              size: 34.r,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: ColorsManager.figmaBannerSky,
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            blurRadius: 4.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(18.w, 12.h, 14.w, 14.h),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 42.w,
                height: 58.h,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                      AssetsManager.figmaReviewBoardIcon,
                      width: 42.w,
                      height: 58.h,
                      fit: BoxFit.fill,
                    ),
                    Positioned(
                      top: 9.h,
                      child: Image.asset(
                        AssetsManager.figmaCyanBar,
                        width: 34.w,
                        height: 10.h,
                        fit: BoxFit.fill,
                      ),
                    ),
                    Positioned(
                      top: 21.h,
                      child: Image.asset(
                        AssetsManager.figmaCyanBar,
                        width: 34.w,
                        height: 10.h,
                        fit: BoxFit.fill,
                      ),
                    ),
                    Positioned(
                      bottom: 10.h,
                      child: Image.asset(
                        AssetsManager.figmaReviewHeartIcon,
                        width: 14.w,
                        height: 13.h,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  5,
                  (i) => GestureDetector(
                    onTap: () => _openWriteReviewSheet(presetStars: i + 1),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 2.w),
                      child: Icon(
                        Icons.star_border_rounded,
                        color: ColorsManager.figmaStarOlive,
                        size: 36.r,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: 36.w),
                  child: Text(
                    widget.doctor.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ColorsManager.figmaNavy,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w800,
                      shadows: _textShadow,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              GestureDetector(
                onTap: _openWriteReviewSheet,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(31.r),
                  child: Container(
                    width: 226.w,
                    height: 48.h,
                    color: ColorsManager.white,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 18.w),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    StringsManager.writeReviewDots,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: ColorsManager.figmaCyan,
                                      fontSize: 19.sp,
                                      fontWeight: FontWeight.w700,
                                      shadows: _textShadow,
                                    ),
                                  ),
                                ),
                                Image.asset(
                                  AssetsManager.figmaWritePenIcon,
                                  width: 32.w,
                                  height: 32.h,
                                  fit: BoxFit.contain,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: IgnorePointer(
                            child: Container(
                              height: 7.h,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0x40000000),
                                    Color(0x00000000),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: 6.w),
                  child: Text(
                    StringsManager.topRatedStudentWeek,
                    style: TextStyle(
                      color: ColorsManager.figmaNavy,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                      shadows: _textShadow,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Message feature for ${widget.doctor.name} coming soon',
                      ),
                    ),
                  );
                },
                child: Container(
                  width: 226.w,
                  height: 53.h,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: BoxDecoration(
                    color: ColorsManager.figmaNavy,
                    borderRadius: BorderRadius.circular(37.r),
                    boxShadow: [
                      BoxShadow(
                        color: ColorsManager.figmaDropShadow,
                        blurRadius: 4.r,
                        offset: Offset(0, 4.h),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          StringsManager.sendMessage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ColorsManager.white,
                            fontSize: 19.sp,
                            fontWeight: FontWeight.w700,
                            shadows: _textShadow,
                          ),
                        ),
                      ),
                      Image.asset(
                        AssetsManager.figmaTelegramSendIcon,
                        width: 28.w,
                        height: 28.h,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(int index) {
    final review = _reviews[index];
    final isLiked = _likedIndices.contains(index);
    final likes = review.likesCount + (isLiked ? 1 : 0);

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: 156.h),
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 10.w, 12.h),
      decoration: BoxDecoration(
        color: ColorsManager.white,
        border: const Border(
          top: BorderSide(color: Color(0x16000000), width: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            blurRadius: 4.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      flex: 48,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              review.date,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: ColorsManager.figmaNavy,
                                fontSize: 14.5.sp,
                                fontWeight: FontWeight.w800,
                                shadows: _textShadow,
                              ),
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Icon(
                            Icons.calendar_month_outlined,
                            color: ColorsManager.figmaTeal,
                            size: 21.r,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Expanded(
                      flex: 52,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            review.reviewerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ColorsManager.figmaNavy,
                              fontSize: 18.5.sp,
                              fontWeight: FontWeight.w800,
                              shadows: _textShadow,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(
                                5,
                                (i) => Icon(
                                  Icons.star_border_rounded,
                                  color: i < review.rating.round()
                                      ? ColorsManager.figmaStarYellow
                                      : ColorsManager.muted,
                                  size: 20.r,
                                  shadows: _textShadow,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Padding(
                  padding: EdgeInsets.only(left: 96.w),
                  child: Text(
                    review.comment,
                    style: TextStyle(
                      color: ColorsManager.figmaTeal,
                      fontSize: 15.5.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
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
                    constraints: BoxConstraints(
                      minWidth: 126.w,
                      minHeight: 32.h,
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: ColorsManager.figmaReviewSurface,
                      border: Border.all(
                        color: isLiked
                            ? ColorsManager.figmaCyan
                            : ColorsManager.figmaTeal,
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '($likes) Likes',
                          style: TextStyle(
                            color: ColorsManager.figmaBlue,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            shadows: _textShadow,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Image.asset(
                          AssetsManager.figmaThumbUpIcon,
                          width: 22.w,
                          height: 22.h,
                          fit: BoxFit.contain,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            width: 102.w,
            height: 102.w,
            padding: EdgeInsets.all(5.r),
            decoration: BoxDecoration(
              color: ColorsManager.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0x14000000)),
              boxShadow: [
                BoxShadow(
                  color: ColorsManager.figmaDropShadow,
                  blurRadius: 5.r,
                  offset: Offset(0, 4.h),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                review.reviewerAvatar,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomReturnButton(BuildContext context) {
    return Container(
      width: double.infinity,
      color: ColorsManager.white,
      padding: EdgeInsets.symmetric(vertical: 10.h),
      alignment: Alignment.center,
      child: GestureDetector(
        onTap: () => Navigator.maybePop(context),
        child: Container(
          width: 276.w,
          height: 34.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: ColorsManager.figmaNavy,
            borderRadius: BorderRadius.circular(14.r),
            boxShadow: [
              BoxShadow(
                color: ColorsManager.figmaDropShadow,
                blurRadius: 4.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                Icons.arrow_back_ios_new_rounded,
                color: ColorsManager.white,
                size: 16.r,
              ),
              Expanded(
                child: Text(
                  StringsManager.returnToDoctorProfile,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ColorsManager.white,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
