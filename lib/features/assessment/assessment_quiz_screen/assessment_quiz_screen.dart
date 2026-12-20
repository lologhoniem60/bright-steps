import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../core/widgets/figma_circle_back_button.dart';
import '../../../models/child_model.dart';

class AssessmentQuizScreen extends StatefulWidget {
  const AssessmentQuizScreen({
    super.key,
    this.assessmentTitle,
    this.child,
  });

  final String? assessmentTitle;
  final ChildModel? child;

  @override
  State<AssessmentQuizScreen> createState() => _AssessmentQuizScreenState();
}

class _AssessmentQuizScreenState extends State<AssessmentQuizScreen> {
  int _questionIndex = 0;
  int? _selectedOption = 0;
  int _score = 0;

  static const List<
      ({
        String prompt,
        String imageAsset,
        int correctIndex,
        List<({String label, String imageAsset})> options,
      })> _questions = [
    (
      prompt: StringsManager.whatIsThis,
      imageAsset: AssetsManager.figmaQuizLionFull,
      correctIndex: 0,
      options: [
        (label: 'Lion', imageAsset: AssetsManager.figmaQuizLionHead),
        (label: 'Cat', imageAsset: AssetsManager.figmaQuizCat),
        (label: 'Dog', imageAsset: AssetsManager.figmaQuizDog),
        (label: 'Elephant', imageAsset: AssetsManager.figmaQuizElephant),
      ],
    ),
    (
      prompt: StringsManager.whatIsThis,
      imageAsset: AssetsManager.figmaQuizCat,
      correctIndex: 1,
      options: [
        (label: 'Lion', imageAsset: AssetsManager.figmaQuizLionHead),
        (label: 'Cat', imageAsset: AssetsManager.figmaQuizCat),
        (label: 'Dog', imageAsset: AssetsManager.figmaQuizDog),
        (label: 'Elephant', imageAsset: AssetsManager.figmaQuizElephant),
      ],
    ),
    (
      prompt: StringsManager.whatIsThis,
      imageAsset: AssetsManager.figmaQuizElephant,
      correctIndex: 3,
      options: [
        (label: 'Lion', imageAsset: AssetsManager.figmaQuizLionHead),
        (label: 'Cat', imageAsset: AssetsManager.figmaQuizCat),
        (label: 'Dog', imageAsset: AssetsManager.figmaQuizDog),
        (label: 'Elephant', imageAsset: AssetsManager.figmaQuizElephant),
      ],
    ),
  ];

  List<Shadow> get _textShadow => [
        Shadow(
          color: ColorsManager.figmaDropShadow,
          offset: Offset(0, 4.h),
          blurRadius: 4.r,
        ),
      ];

  String get _childName {
    final name = widget.child?.name?.trim();
    if (name != null && name.isNotEmpty) return name;
    return 'Ahmed Mohamed';
  }

  String get _ageText {
    final raw = widget.child?.birthDate;
    if (raw != null && raw.isNotEmpty) {
      final dob = DateTime.tryParse(raw);
      if (dob != null) {
        final now = DateTime.now();
        var years = now.year - dob.year;
        if (now.month < dob.month ||
            (now.month == dob.month && now.day < dob.day)) {
          years--;
        }
        if (years > 0) {
          return 'Age: $years ${years == 1 ? 'year' : 'years'}';
        }
      }
    }
    return 'Age: 6 years';
  }

  void _onNext() {
    final current = _questions[_questionIndex];
    if (_selectedOption == current.correctIndex) {
      _score++;
    }
    if (_questionIndex < _questions.length - 1) {
      setState(() {
        _questionIndex++;
        _selectedOption = null;
      });
    } else {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          title: Row(
            children: [
              Image.asset(
                AssetsManager.figmaTrophyGold,
                width: 36.r,
                height: 36.r,
              ),
              SizedBox(width: 8.w),
              const Text(StringsManager.youreDoingGreat),
            ],
          ),
          content: Text(
            'You scored $_score out of ${_questions.length}!',
            style: TextStyle(
              color: ColorsManager.figmaNavy,
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: const Text(StringsManager.done),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_questionIndex];
    const totalQuestions = 10;
    final progress = (_questionIndex + 6) / totalQuestions;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F9FF),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: Image.asset(
              AssetsManager.figmaGamesBg,
              width: double.infinity,
              fit: BoxFit.fitWidth,
              alignment: Alignment.bottomCenter,
            ),
          ),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: 132.h),
              child: Column(
                children: [
                  _buildTopHeader(),
                  SizedBox(height: 12.h),
                  _buildSubtitlePill(),
                  SizedBox(height: 16.h),
                  _buildChildSummaryCard(),
                  SizedBox(height: 18.h),
                  _buildProgressBar(
                    currentNumber: _questionIndex + 1,
                    total: totalQuestions,
                    progress: progress,
                  ),
                  _buildWhiteQuestionPanel(question),
                  SizedBox(height: 16.h),
                  _buildNextButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: FigmaCircleBackButton(),
          ),
          SizedBox(height: 2.h),
          Text(
            StringsManager.childsAssessment,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ColorsManager.figmaNavy,
              fontSize: 28.sp,
              fontWeight: FontWeight.w800,
              shadows: _textShadow,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitlePill() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: ColorsManager.figmaHeaderBlue,
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            offset: Offset(0, 4.h),
            blurRadius: 4.r,
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          StringsManager.answerQuestionsSubtitle,
          maxLines: 1,
          style: TextStyle(
            color: ColorsManager.figmaNavy,
            fontSize: 13.5.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildChildSummaryCard() {
    final avatarPath = widget.child?.avatarId != null
        ? AssetsManager.assetFromAvatarId(widget.child!.avatarId)
        : AssetsManager.figmaProfileBoyAvatar;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 14.w),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: ColorsManager.figmaProfileCardBg,
        borderRadius: BorderRadius.circular(56.r),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            offset: Offset(0, 4.h),
            blurRadius: 5.r,
          ),
        ],
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 88.w,
                height: 88.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ColorsManager.figmaSkySurface.withValues(alpha: 0.55),
                ),
                padding: EdgeInsets.all(4.r),
                child: ClipOval(
                  child: Image.asset(avatarPath, fit: BoxFit.contain),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 24.r,
                  height: 24.r,
                  decoration: const BoxDecoration(
                    color: ColorsManager.figmaBlue,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.edit_rounded,
                    color: ColorsManager.white,
                    size: 13.r,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(width: 12.w),
          Container(
            width: 2.5.w,
            height: 78.h,
            color: ColorsManager.figmaCyan,
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _childName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ColorsManager.figmaNavy,
                    fontSize: 21.sp,
                    fontWeight: FontWeight.w800,
                    shadows: _textShadow,
                  ),
                ),
                SizedBox(height: 5.h),
                Row(
                  children: [
                    Image.asset(
                      AssetsManager.figmaIconPuzzleBlue,
                      width: 24.r,
                      height: 24.r,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      StringsManager.autism,
                      style: TextStyle(
                        color: ColorsManager.figmaNavy,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 5.h),
                Row(
                  children: [
                    Image.asset(
                      AssetsManager.figmaIconCalendarAge,
                      width: 22.r,
                      height: 22.r,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      _ageText,
                      style: TextStyle(
                        color: ColorsManager.figmaNavy,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar({
    required int currentNumber,
    required int total,
    required double progress,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
      decoration: BoxDecoration(
        color: ColorsManager.figmaSlotActive,
        borderRadius: BorderRadius.vertical(top: Radius.circular(8.r)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.star_rounded,
            color: const Color(0xFF8BC34A),
            size: 22.r,
          ),
          SizedBox(width: 6.w),
          Text(
            'Question $currentNumber of $total',
            style: TextStyle(
              color: ColorsManager.figmaNavy,
              fontSize: 16.5.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(width: 18.w),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: LinearProgressIndicator(
                value: progress.clamp(0.15, 1.0),
                minHeight: 10.h,
                backgroundColor: const Color(0xFFDCE4EC),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF56D859),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhiteQuestionPanel(
    ({
      String prompt,
      String imageAsset,
      int correctIndex,
      List<({String label, String imageAsset})> options,
    }) question,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 18.h),
      decoration: BoxDecoration(
        color: ColorsManager.white,
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow.withValues(alpha: 0.25),
            offset: Offset(0, 4.h),
            blurRadius: 6.r,
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 92.h,
                width: double.infinity,
                child: Center(
                  child: Image.asset(
                    question.imageAsset,
                    height: 88.h,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Positioned(
                right: 10.w,
                top: 4.h,
                child: GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Playing question audio...'),
                        behavior: SnackBarBehavior.floating,
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  child: Container(
                    width: 62.w,
                    height: 44.h,
                    decoration: BoxDecoration(
                      color: ColorsManager.figmaHeaderBlue,
                      borderRadius: BorderRadius.circular(10.r),
                      boxShadow: [
                        BoxShadow(
                          color: ColorsManager.figmaDropShadow,
                          offset: Offset(0, 4.h),
                          blurRadius: 4.r,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.volume_up_outlined,
                      color: ColorsManager.black,
                      size: 30.r,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Container(
            width: double.infinity,
            margin: EdgeInsets.symmetric(horizontal: 26.w),
            padding: EdgeInsets.symmetric(vertical: 8.h),
            decoration: BoxDecoration(
              color: ColorsManager.figmaAssessGreatBg,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Text(
              question.prompt,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ColorsManager.figmaNavy,
                fontSize: 20.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          SizedBox(height: 18.h),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: question.options.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 16.h,
              childAspectRatio: 2.02,
            ),
            itemBuilder: (context, index) {
              final option = question.options[index];
              final isSelected = _selectedOption == index;
              return GestureDetector(
                onTap: () => setState(() => _selectedOption = index),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: ColorsManager.white,
                        borderRadius: BorderRadius.circular(4.r),
                        border: isSelected
                            ? Border.all(
                                color: ColorsManager.figmaNavy
                                    .withValues(alpha: 0.7),
                                width: 1.5,
                              )
                            : Border.all(
                                color: const Color(0xFFEAF0F6),
                                width: 1,
                              ),
                        boxShadow: [
                          BoxShadow(
                            color: ColorsManager.figmaDropShadow
                                .withValues(alpha: 0.28),
                            offset: Offset(0, 4.h),
                            blurRadius: 4.r,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 64.w,
                            height: 64.h,
                            child: Image.asset(
                              option.imageAsset,
                              fit: BoxFit.contain,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.center,
                              child: Text(
                                option.label,
                                style: TextStyle(
                                  color: ColorsManager.figmaNavy,
                                  fontSize:
                                      option.label.length > 5 ? 19.sp : 25.sp,
                                  fontWeight: FontWeight.w800,
                                  shadows: [
                                    Shadow(
                                      color: ColorsManager.figmaDropShadow
                                          .withValues(alpha: 0.25),
                                      offset: Offset(0, 3.h),
                                      blurRadius: 3.r,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Positioned(
                        right: -10.w,
                        top: -16.h,
                        child: CustomPaint(
                          size: Size(42.r, 42.r),
                          painter: _GreenCheckPainter(),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNextButton() {
    return GestureDetector(
      onTap: _onNext,
      child: Container(
        width: 224.w,
        height: 38.h,
        decoration: BoxDecoration(
          color: ColorsManager.figmaSlotActive,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: ColorsManager.figmaDropShadow,
              offset: Offset(0, 4.h),
              blurRadius: 4.r,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              StringsManager.next,
              style: TextStyle(
                color: ColorsManager.figmaNavy,
                fontSize: 19.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(width: 10.w),
            Image.asset(
              AssetsManager.figmaPlayBlue,
              width: 24.r,
              height: 24.r,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }
}

class _GreenCheckPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final shadowPaint = Paint()
      ..color = const Color(0x30000000)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.14
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final checkPaint = Paint()
      ..color = const Color(0xFF4CC936)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.14
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(size.width * 0.14, size.height * 0.48)
      ..lineTo(size.width * 0.40, size.height * 0.78)
      ..lineTo(size.width * 0.90, size.height * 0.16);

    canvas.save();
    canvas.translate(0, 2);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();
    canvas.drawPath(path, checkPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
