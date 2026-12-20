import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../core/widgets/figma_circle_back_button.dart';

class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  int? _selectedCondition;

  static const List<({String label, String imageAsset, Color bgColor})>
      _conditions = [
    (
      label: StringsManager.autism,
      imageAsset: AssetsManager.figmaCondAutism,
      bgColor: ColorsManager.figmaCondPurple,
    ),
    (
      label: 'Down\nSyndrome',
      imageAsset: AssetsManager.figmaCondDownSyndrome,
      bgColor: ColorsManager.figmaCondBlue,
    ),
    (
      label: StringsManager.adhd,
      imageAsset: AssetsManager.figmaCondAdhd,
      bgColor: ColorsManager.figmaCondAmber,
    ),
    (
      label: StringsManager.speechDelay,
      imageAsset: AssetsManager.figmaCondSpeechDelay,
      bgColor: ColorsManager.figmaCondTeal,
    ),
  ];

  static const List<({String title, String imageAsset, String playAsset})>
      _games = [
    (
      title: StringsManager.puzzleFun,
      imageAsset: AssetsManager.figmaGamePuzzleFun,
      playAsset: AssetsManager.figmaPlayBlue,
    ),
    (
      title: StringsManager.shapeMatch,
      imageAsset: AssetsManager.figmaGameShapeMatch,
      playAsset: AssetsManager.figmaPlayBlue,
    ),
    (
      title: StringsManager.memoryGame,
      imageAsset: AssetsManager.figmaGameMemory,
      playAsset: AssetsManager.figmaPlayTeal,
    ),
    (
      title: StringsManager.coloringTime,
      imageAsset: AssetsManager.figmaGameColoring,
      playAsset: AssetsManager.figmaPlayBlue,
    ),
    (
      title: StringsManager.sortingFun,
      imageAsset: AssetsManager.figmaGameSorting,
      playAsset: AssetsManager.figmaPlayTeal,
    ),
    (
      title: StringsManager.numbersGame,
      imageAsset: AssetsManager.figmaGameNumbers,
      playAsset: AssetsManager.figmaPlayTeal,
    ),
  ];

  List<Shadow> get _textShadow => [
        Shadow(
          color: ColorsManager.figmaDropShadow,
          offset: Offset(0, 4.h),
          blurRadius: 4.r,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFF),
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
              padding: EdgeInsets.fromLTRB(8.w, 10.h, 8.w, 148.h),
              child: Column(
                children: [
                  _buildHeader(),
                  SizedBox(height: 8.h),
                  _buildConditionPill(),
                  SizedBox(height: 18.h),
                  _buildConditionsRow(),
                  SizedBox(height: 12.h),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _games.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14.w,
                      mainAxisSpacing: 26.h,
                      childAspectRatio: 1.38,
                    ),
                    itemBuilder: (context, index) {
                      final game = _games[index];
                      return _buildGameCard(
                        title: game.title,
                        imageAsset: game.imageAsset,
                        playAsset: game.playAsset,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${game.title} — Coming soon!',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: Row(
        children: [
          const FigmaCircleBackButton(),
          Expanded(
            child: Center(
              child: Text(
                StringsManager.games,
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
            AssetsManager.figmaIconGamepad,
            width: 58.w,
            height: 46.h,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }

  Widget _buildConditionPill() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 9.h),
      decoration: BoxDecoration(
        color: ColorsManager.figmaHeaderBlue,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            offset: Offset(0, 4.h),
            blurRadius: 4.r,
          ),
        ],
      ),
      child: Text(
        StringsManager.chooseChildCondition,
        style: TextStyle(
          color: ColorsManager.figmaNavy,
          fontSize: 16.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildConditionsRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(_conditions.length, (index) {
        final item = _conditions[index];
        final isSelected = _selectedCondition == index;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w),
            child: GestureDetector(
              onTap: () => setState(() {
                _selectedCondition = isSelected ? null : index;
              }),
              child: Column(
                children: [
                  Container(
                    height: 74.h,
                    width: double.infinity,
                    padding: EdgeInsets.all(5.r),
                    decoration: BoxDecoration(
                      color: item.bgColor,
                      borderRadius: BorderRadius.circular(7.r),
                      border: isSelected
                          ? Border.all(
                              color: ColorsManager.figmaBlue,
                              width: 2,
                            )
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: ColorsManager.figmaDropShadow,
                          offset: Offset(0, 4.h),
                          blurRadius: 4.r,
                        ),
                      ],
                    ),
                    child: Image.asset(item.imageAsset, fit: BoxFit.contain),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    item.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                      color: ColorsManager.figmaNavy,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.12,
                      shadows: _textShadow,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildGameCard({
    required String title,
    required String imageAsset,
    required String playAsset,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: ColorsManager.white,
          boxShadow: [
            BoxShadow(
              color: ColorsManager.figmaDropShadow,
              offset: Offset(0, 4.h),
              blurRadius: 5.r,
              spreadRadius: 1.r,
            ),
          ],
        ),
        child: Center(
          child: AspectRatio(
            aspectRatio: 640 / 392,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(imageAsset, fit: BoxFit.fill),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: FractionallySizedBox(
                    heightFactor: 0.30,
                    widthFactor: 1.0,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                title,
                                maxLines: 1,
                                style: TextStyle(
                                  color: ColorsManager.figmaNavy,
                                  fontSize: 17.5.sp,
                                  fontWeight: FontWeight.w800,
                                  shadows: [
                                    Shadow(
                                      color: ColorsManager.figmaDropShadow
                                          .withValues(alpha: 0.3),
                                      offset: Offset(0, 3.h),
                                      blurRadius: 3.r,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Image.asset(
                            playAsset,
                            width: 21.r,
                            height: 21.r,
                            fit: BoxFit.contain,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
