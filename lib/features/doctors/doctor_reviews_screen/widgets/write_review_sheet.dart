import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/resources/colors_manager.dart';
import '../../../../core/resources/strings_manager.dart';

class WriteReviewSheet extends StatefulWidget {
  const WriteReviewSheet({
    super.key,
    required this.doctorName,
    required this.initialRating,
  });

  final String doctorName;
  final int initialRating;

  @override
  State<WriteReviewSheet> createState() => _WriteReviewSheetState();
}

class _WriteReviewSheetState extends State<WriteReviewSheet> {
  late final TextEditingController _controller;
  late int _rating;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _rating = widget.initialRating;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        22.w,
        22.h,
        22.w,
        MediaQuery.of(context).viewInsets.bottom + 26.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${StringsManager.writeReview} - ${widget.doctorName}',
            style: TextStyle(
              color: ColorsManager.navy,
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 14.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              5,
              (i) => IconButton(
                onPressed: () => setState(() => _rating = i + 1),
                icon: Icon(
                  i < _rating
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: const Color(0xFFFFB300),
                  size: 36.r,
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          TextField(
            controller: _controller,
            maxLines: 3,
            style: TextStyle(fontSize: 15.sp, color: ColorsManager.ink),
            decoration: InputDecoration(
              hintText: 'Share your experience (optional)...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18.r),
              ),
            ),
          ),
          SizedBox(height: 18.h),
          SizedBox(
            width: double.infinity,
            height: 50.h,
            child: FilledButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  (rating: _rating, comment: _controller.text.trim()),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: ColorsManager.navy,
                shape: const StadiumBorder(),
              ),
              child: Text(
                'Submit Review',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15.sp),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
