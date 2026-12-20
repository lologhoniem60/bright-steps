import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/resources/assets_manager.dart';
import '../../../../core/resources/colors_manager.dart';
import '../../../../core/resources/strings_manager.dart';
import '../../../../core/widgets/figma_circle_back_button.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key, this.onBackTap});

  final VoidCallback? onBackTap;

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  int _selectedCondition = 0;
  int? _expandedIndex;

  static const List<({String label, String iconAsset})> _conditions = [
    (label: StringsManager.autism, iconAsset: AssetsManager.figmaFaqTabAutism),
    (label: StringsManager.adhd, iconAsset: AssetsManager.figmaFaqTabAdhd),
    (
      label: StringsManager.speechDelay,
      iconAsset: AssetsManager.figmaFaqTabSpeech,
    ),
    (
      label: StringsManager.downSyndrome,
      iconAsset: AssetsManager.figmaIconStar3d,
    ),
  ];

  static const List<({Color bgColor, String iconAsset})> _cardStyles = [
    (
      bgColor: ColorsManager.figmaFaqBlueCard,
      iconAsset: AssetsManager.figmaFaqQ1Signs,
    ),
    (
      bgColor: ColorsManager.figmaFaqYellowCard,
      iconAsset: AssetsManager.figmaFaqQ2Upset,
    ),
    (
      bgColor: ColorsManager.figmaFaqPurpleCard,
      iconAsset: AssetsManager.figmaFaqQ3Risks,
    ),
    (
      bgColor: ColorsManager.figmaFaqRedCard,
      iconAsset: AssetsManager.figmaFaqQ4Help,
    ),
    (
      bgColor: ColorsManager.figmaFaqGreenCard,
      iconAsset: AssetsManager.figmaFaqQ5Friends,
    ),
    (
      bgColor: ColorsManager.figmaFaqSkyCard,
      iconAsset: AssetsManager.figmaFaqQ6Cooperation,
    ),
  ];

  static const Map<int, List<({String question, String answer})>> _faqByCondition =
      {
    0: [
      (
        question: 'What are the signs and\nsymptoms of autism?',
        answer:
            'Common signs include differences in eye contact, delayed speech or communication, repetitive movements, and strong preferences for predictable routines.',
      ),
      (
        question: 'What might upset a\nchild with autism?',
        answer:
            'Sudden routine changes, loud noises, bright lights, crowded spaces, or difficulty expressing needs can feel overwhelming.',
      ),
      (
        question: 'What are the possible\nrisks or challenges?',
        answer:
            'Children may experience sensory sensitivities, social communication hurdles, or sleep and feeding difficulties that improve with early support.',
      ),
      (
        question: 'How can we help our\nchild with autism?',
        answer:
            'Use clear visual schedules, calm praise, consistent routines, and work closely with speech and behavioral specialists.',
      ),
      (
        question: 'How can I help my\nchild make friends?',
        answer:
            'Practice turn-taking at home, arrange short playdates around shared interests, and gently coach social cues.',
      ),
      (
        question: 'How can I encourage\ncooperation?',
        answer:
            'Give one simple instruction at a time, offer visual choices, and reward small steps immediately with positive reinforcement.',
      ),
    ],
    1: [
      (
        question: 'What are the signs and\nsymptoms of ADHD?',
        answer:
            'Difficulty sustaining attention, frequent fidgeting, impulsive actions, and trouble finishing multi-step tasks are common signs.',
      ),
      (
        question: 'What might upset a\nchild with ADHD?',
        answer:
            'Long waiting times, noisy distractions, unclear expectations, or feeling corrected repeatedly can cause frustration.',
      ),
      (
        question: 'What are the possible\nrisks or challenges?',
        answer:
            'Without structured support, children may struggle with classroom focus, organization, and self-esteem.',
      ),
      (
        question: 'How can we help our\nchild with ADHD?',
        answer:
            'Break tasks into short chunks, build movement breaks into the day, and use timers and checklists.',
      ),
      (
        question: 'How can I help my\nchild make friends?',
        answer:
            'Model listening and sharing, choose structured group activities, and praise kind social moments.',
      ),
      (
        question: 'How can I encourage\ncooperation?',
        answer:
            'Make eye contact before giving directions, keep instructions brief, and celebrate effort right away.',
      ),
    ],
    2: [
      (
        question: 'What are the signs of\nspeech delay?',
        answer:
            'Using fewer words than peers, difficulty combining words, or trouble being understood by family members can indicate speech delay.',
      ),
      (
        question: 'What might frustrate a\nchild with speech delay?',
        answer:
            'Not being understood when asking for something or feeling rushed to speak can lead to frustration.',
      ),
      (
        question: 'What are the possible\nchallenges?',
        answer:
            'Delayed expressive or receptive language can affect early social play and school readiness if left unsupported.',
      ),
      (
        question: 'How can we help at\nhome?',
        answer:
            'Talk through daily routines, read picture books together daily, pause patiently for responses, and expand on your child\'s words.',
      ),
      (
        question: 'How can I help my\nchild make friends?',
        answer:
            'Encourage playful games that rely on gestures, songs, and shared toys alongside simple spoken phrases.',
      ),
      (
        question: 'How can I encourage\ncooperation?',
        answer:
            'Pair words with pointing or pictures and praise every communication attempt—spoken or gestured.',
      ),
    ],
    3: [
      (
        question: 'How does Down Syndrome\naffect learning?',
        answer:
            'Children often learn best visually and benefit from repetition, clear modeling, and encouraging step-by-step practice.',
      ),
      (
        question: 'What might overwhelm\nmy child?',
        answer:
            'Fast-paced instructions, fatigue, or unfamiliar environments without preparation can feel overwhelming.',
      ),
      (
        question: 'What support helps\nmost early on?',
        answer:
            'Early speech therapy, occupational therapy, and playful fine-motor activities build strong independence.',
      ),
      (
        question: 'How can we help our\nchild thrive daily?',
        answer:
            'Use consistent routines, visual aids, songs, and plenty of joyful encouragement.',
      ),
      (
        question: 'How can I help my\nchild make friends?',
        answer:
            'Include your child in community playgroups and coach simple greetings and shared games.',
      ),
      (
        question: 'How can I encourage\ncooperation?',
        answer:
            'Use warm praise, clear visual cues, and celebrate every milestone together.',
      ),
    ],
  };

  List<Shadow> get _textShadow => [
        Shadow(
          color: ColorsManager.figmaDropShadow,
          offset: Offset(0, 4.h),
          blurRadius: 4.r,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final items = _faqByCondition[_selectedCondition] ?? _faqByCondition[0]!;

    return Scaffold(
      backgroundColor: ColorsManager.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: 20.h),
          child: Column(
            children: [
              _buildHeader(),
              SizedBox(height: 18.h),
              _buildConditionTabs(),
              SizedBox(height: 22.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                child: Column(
                  children: List.generate(items.length, (index) {
                    final item = items[index];
                    final style = _cardStyles[index % _cardStyles.length];
                    final isExpanded = _expandedIndex == index;
                    return Padding(
                      padding: EdgeInsets.only(bottom: 16.h),
                      child: _buildFaqCard(
                        question: item.question,
                        answer: item.answer,
                        bgColor: style.bgColor,
                        iconAsset: style.iconAsset,
                        isExpanded: isExpanded,
                        onTap: () {
                          setState(() {
                            _expandedIndex = isExpanded ? null : index;
                          });
                        },
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 10.h),
      decoration: BoxDecoration(
        color: ColorsManager.figmaFaqHeaderBg,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28.r)),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            offset: Offset(0, 4.h),
            blurRadius: 4.r,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: FigmaCircleBackButton(onTap: widget.onBackTap),
          ),
          SizedBox(width: 4.w),
          Image.asset(
            AssetsManager.figmaFaqBoy,
            width: 88.w,
            height: 92.h,
            fit: BoxFit.contain,
          ),
          Expanded(
            child: Center(
              child: Text(
                StringsManager.faq,
                style: TextStyle(
                  color: ColorsManager.figmaNavy,
                  fontSize: 32.sp,
                  fontWeight: FontWeight.w800,
                  shadows: _textShadow,
                ),
              ),
            ),
          ),
          Image.asset(
            AssetsManager.figmaFaqGirl,
            width: 88.w,
            height: 92.h,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }

  Widget _buildConditionTabs() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Row(
        children: [
          Expanded(child: _buildConditionGroupBox(0, 1)),
          SizedBox(width: 8.w),
          Expanded(child: _buildConditionGroupBox(2, 3)),
        ],
      ),
    );
  }

  Widget _buildConditionGroupBox(int firstIndex, int secondIndex) {
    return Container(
      height: 64.h,
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 11.h),
      decoration: BoxDecoration(
        color: ColorsManager.white,
        borderRadius: BorderRadius.circular(9.r),
        border: Border.all(
          color: ColorsManager.figmaFaqTabOuterBorder,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            offset: Offset(0, 4.h),
            blurRadius: 4.r,
            spreadRadius: 2.r,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(child: _buildConditionChip(firstIndex)),
          SizedBox(width: 8.w),
          Expanded(child: _buildConditionChip(secondIndex)),
        ],
      ),
    );
  }

  Widget _buildConditionChip(int index) {
    final condition = _conditions[index];
    final isSelected = _selectedCondition == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCondition = index;
          _expandedIndex = null;
        });
      },
      child: Container(
        height: 38.h,
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        decoration: BoxDecoration(
          color: isSelected
              ? ColorsManager.figmaFaqTabActiveBlue
              : ColorsManager.white,
          borderRadius: BorderRadius.circular(3.r),
          border: Border.all(color: ColorsManager.figmaTeal, width: 1),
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
            Image.asset(
              condition.iconAsset,
              width: 19.r,
              height: 19.r,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 3.w),
            Flexible(
              child: Text(
                condition.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ColorsManager.figmaNavy,
                  fontSize: index >= 2 ? 9.5.sp : 11.sp,
                  fontWeight: FontWeight.w700,
                  height: 1.05,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqCard({
    required String question,
    required String answer,
    required Color bgColor,
    required String iconAsset,
    required bool isExpanded,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: ColorsManager.figmaDropShadow,
              offset: Offset(0, 4.h),
              blurRadius: 6.r,
              spreadRadius: 1.r,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 64.w,
                  height: 58.h,
                  child: Image.asset(iconAsset, fit: BoxFit.contain),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    question,
                    style: TextStyle(
                      color: ColorsManager.figmaNavy,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: isExpanded ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: ColorsManager.figmaNavy,
                    size: 28.r,
                  ),
                ),
              ],
            ),
            if (isExpanded) ...[
              SizedBox(height: 8.h),
              Padding(
                padding: EdgeInsets.only(left: 74.w, right: 8.w, bottom: 4.h),
                child: Text(
                  answer,
                  style: TextStyle(
                    color: ColorsManager.figmaNavy.withValues(alpha: 0.85),
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
