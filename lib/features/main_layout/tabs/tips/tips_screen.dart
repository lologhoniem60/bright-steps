import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/prefs_manager/prefs_manager.dart';
import '../../../../core/resources/assets_manager.dart';
import '../../../../core/resources/colors_manager.dart';
import '../../../../core/resources/strings_manager.dart';
import '../../../../core/widgets/figma_circle_back_button.dart';
import '../../../../models/material_model.dart';
import 'materials_service.dart';
import 'widgets/material_reader_sheet.dart';

class TipsScreen extends StatefulWidget {
  const TipsScreen({
    super.key,
    this.onBackTap,
    this.loadFromApi = true,
    this.refreshSignal = 0,
  });

  final VoidCallback? onBackTap;
  final bool loadFromApi;
  final int refreshSignal;

  @override
  State<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends State<TipsScreen> {
  static const List<({String label, String apiValue, String iconAsset})>
      _conditions = [
    (
      label: StringsManager.adhd,
      apiValue: 'adhd',
      iconAsset: AssetsManager.figmaFaqTabAdhd,
    ),
    (
      label: StringsManager.autism,
      apiValue: 'autism',
      iconAsset: AssetsManager.figmaFaqTabAutism,
    ),
    (
      label: StringsManager.downSyndrome,
      apiValue: 'down-syndrome',
      iconAsset: AssetsManager.figmaIconStar3d,
    ),
    (
      label: StringsManager.speechDelay,
      apiValue: 'speech-delay',
      iconAsset: AssetsManager.figmaFaqTabSpeech,
    ),
  ];

  static const List<String> _fallbackVideoThumbs = [
    AssetsManager.figmaTipCommunicate,
    AssetsManager.figmaTipListening,
    AssetsManager.figmaTipSpeech,
    AssetsManager.figmaTipPlay,
  ];

  int _selectedConditionIndex = 0;
  late String _selectedAgeGroup;
  int? _lastChildId;
  MaterialTypeKind? _selectedTypeFilter;

  List<MaterialModel> _materials = const [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedConditionIndex = 0;
    _lastChildId = PrefsManager.getChildId();
    _selectedAgeGroup = MaterialModel.ageGroupFromBirthDate(
      PrefsManager.getChildBirthDate(),
    );
    if (widget.loadFromApi) {
      _loadMaterials();
    }
  }

  @override
  void didUpdateWidget(covariant TipsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshSignal != oldWidget.refreshSignal && widget.loadFromApi) {
      final currentChildId = PrefsManager.getChildId();
      if (currentChildId != _lastChildId) {
        _lastChildId = currentChildId;
        _selectedAgeGroup = MaterialModel.ageGroupFromBirthDate(
          PrefsManager.getChildBirthDate(),
        );
      }
      _loadMaterials(silent: _materials.isNotEmpty);
    }
  }

  String get _activeConditionApi => _conditions[_selectedConditionIndex].apiValue;
  String get _activeConditionLabel => _conditions[_selectedConditionIndex].label;

  Future<void> _loadMaterials({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    final result = await MaterialsService.fetchMaterials(
      condition: _activeConditionApi,
      ageGroup: _selectedAgeGroup,
    );
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result.isSuccess) {
        _materials = result.materials;
        _errorMessage = null;
      } else if (!silent) {
        _errorMessage = result.errorMessage;
      }
    });
  }

  List<MaterialModel> get _visibleMaterials {
    if (_selectedTypeFilter == null) return _materials;
    return _materials.where((m) => m.kind == _selectedTypeFilter).toList();
  }

  Future<void> _openMaterial(MaterialModel material) async {
    if (material.kind == MaterialTypeKind.text) {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => MaterialReaderSheet(
          material: material,
          conditionLabel: _activeConditionLabel,
        ),
      );
      return;
    }

    final targetUrl = material.resolvedUrl;
    if (targetUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No link or file is attached to this item.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final uri = Uri.tryParse(targetUrl);
    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid resource URL.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    var launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched) {
      launched = await launchUrl(uri, mode: LaunchMode.platformDefault);
    }

    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open this resource.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  List<Shadow> get _textShadow => [
        Shadow(
          color: ColorsManager.figmaDropShadow,
          offset: Offset(0, 4.h),
          blurRadius: 4.r,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final visible = _visibleMaterials;

    return Scaffold(
      backgroundColor: ColorsManager.white,
      body: SafeArea(
        child: RefreshIndicator(
          color: ColorsManager.figmaBlue,
          onRefresh: _loadMaterials,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(bottom: 24.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                SizedBox(height: 14.h),
                _buildBanner(),
                SizedBox(height: 18.h),
                _buildConditionChips(),
                SizedBox(height: 12.h),
                _buildTypeAndAgeRow(),
                SizedBox(height: 18.h),
                _buildMaterialsBody(visible),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 16.h),
      decoration: BoxDecoration(
        color: ColorsManager.figmaTipsHeaderBg,
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            offset: Offset(0, 4.h),
            blurRadius: 4.r,
            spreadRadius: 2.r,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              FigmaCircleBackButton(onTap: widget.onBackTap),
              Expanded(
                child: Center(
                  child: Text(
                    StringsManager.tips,
                    style: TextStyle(
                      color: ColorsManager.figmaNavy,
                      fontSize: 32.sp,
                      fontWeight: FontWeight.w700,
                      shadows: _textShadow,
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 34.w,
                height: 34.w,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      color: ColorsManager.figmaNavy,
                      size: 28.r,
                    ),
                    Positioned(
                      right: 4.w,
                      top: 4.h,
                      child: Container(
                        width: 8.r,
                        height: 8.r,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF5252),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 9.h),
            decoration: BoxDecoration(
              color: ColorsManager.figmaTipsPillBg,
              borderRadius: BorderRadius.circular(22.r),
              boxShadow: [
                BoxShadow(
                  color: ColorsManager.figmaDropShadow,
                  offset: Offset(0, 4.h),
                  blurRadius: 4.r,
                ),
              ],
            ),
            child: Text(
              StringsManager.helpfulVideosForParents,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ColorsManager.figmaNavy,
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
                shadows: _textShadow,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      height: 122.h,
      decoration: BoxDecoration(
        color: ColorsManager.figmaTipsBannerBg,
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            offset: Offset(0, 4.h),
            blurRadius: 4.r,
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Row(
            children: [
              SizedBox(
                width: 170.w,
                height: 122.h,
                child: Image.asset(
                  AssetsManager.figmaTipsBannerMomChild,
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomLeft,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: 18.w),
                  child: Text(
                    StringsManager.tipsBannerHeadline,
                    style: TextStyle(
                      color: ColorsManager.figmaNavy,
                      fontSize: 19.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.22,
                      shadows: _textShadow,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            right: 14.w,
            top: 14.h,
            child: Image.asset(
              AssetsManager.figmaIconStar3d,
              width: 16.r,
              height: 16.r,
            ),
          ),
          Positioned(
            right: 14.w,
            bottom: 10.h,
            child: Image.asset(
              AssetsManager.figmaIconStar3d,
              width: 16.r,
              height: 16.r,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConditionChips() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: Row(
        children: List.generate(_conditions.length, (index) {
          final cond = _conditions[index];
          final isSelected = _selectedConditionIndex == index;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index < _conditions.length - 1 ? 6.w : 0,
              ),
              child: GestureDetector(
                onTap: () {
                  if (_selectedConditionIndex == index) return;
                  setState(() => _selectedConditionIndex = index);
                  if (widget.loadFromApi) _loadMaterials();
                },
                child: Container(
                  height: 36.h,
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? ColorsManager.figmaChipActiveBlue
                        : ColorsManager.figmaChipLightBg,
                    borderRadius: BorderRadius.circular(5.r),
                    border: isSelected
                        ? null
                        : Border.all(color: ColorsManager.figmaTeal, width: 1),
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
                        cond.iconAsset,
                        width: 16.r,
                        height: 16.r,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(width: 3.w),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            cond.label,
                            maxLines: 1,
                            style: TextStyle(
                              color: ColorsManager.figmaNavy,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              shadows: _textShadow,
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
        }),
      ),
    );
  }

  Widget _buildTypeAndAgeRow() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildTypePill(
                    label: 'Videos',
                    icon: Icons.play_circle_outline_rounded,
                    kind: MaterialTypeKind.video,
                  ),
                  SizedBox(width: 6.w),
                  _buildTypePill(
                    label: 'Articles',
                    icon: Icons.article_outlined,
                    kind: MaterialTypeKind.text,
                  ),
                  SizedBox(width: 6.w),
                  _buildTypePill(
                    label: 'PDFs',
                    icon: Icons.picture_as_pdf_outlined,
                    kind: MaterialTypeKind.pdf,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            height: 34.h,
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            decoration: BoxDecoration(
              color: ColorsManager.white,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: ColorsManager.figmaTeal, width: 1),
              boxShadow: [
                BoxShadow(
                  color: ColorsManager.figmaDropShadow.withValues(alpha: 0.25),
                  offset: Offset(0, 3.h),
                  blurRadius: 4.r,
                ),
              ],
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedAgeGroup,
                isDense: true,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: ColorsManager.figmaNavy,
                  size: 18.r,
                ),
                style: TextStyle(
                  color: ColorsManager.figmaNavy,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                ),
                items: MaterialModel.ageGroups
                    .map(
                      (age) => DropdownMenuItem<String>(
                        value: age,
                        child: Text('Age $age'),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null || value == _selectedAgeGroup) return;
                  setState(() => _selectedAgeGroup = value);
                  if (widget.loadFromApi) _loadMaterials();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypePill({
    required String label,
    required IconData icon,
    required MaterialTypeKind kind,
  }) {
    final isSelected = _selectedTypeFilter == kind;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTypeFilter = isSelected ? null : kind;
        });
      },
      child: Container(
        height: 32.h,
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        decoration: BoxDecoration(
          color: isSelected
              ? ColorsManager.figmaNavy
              : ColorsManager.figmaIceBlue,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isSelected
                ? ColorsManager.figmaNavy
                : ColorsManager.figmaTeal,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15.r,
              color: isSelected ? ColorsManager.white : ColorsManager.figmaNavy,
            ),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? ColorsManager.white
                    : ColorsManager.figmaNavy,
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialsBody(List<MaterialModel> visible) {
    if (_isLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 56.h),
        child: const Center(
          child: CircularProgressIndicator(color: ColorsManager.figmaBlue),
        ),
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 44.h),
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
              onPressed: _loadMaterials,
              style: FilledButton.styleFrom(
                backgroundColor: ColorsManager.figmaNavy,
                shape: const StadiumBorder(),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (visible.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 52.h),
        child: Text(
          'No materials found for $_activeConditionLabel (Ages $_selectedAgeGroup).',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: ColorsManager.figmaTeal,
            fontSize: 15.5.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: visible.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 22.h,
          childAspectRatio: 0.98,
        ),
        itemBuilder: (context, index) => _buildMaterialCard(
          visible[index],
          index,
        ),
      ),
    );
  }

  Widget _buildMaterialCard(MaterialModel material, int index) {
    return GestureDetector(
      onTap: () => _openMaterial(material),
      child: Container(
        padding: EdgeInsets.fromLTRB(10.w, 10.h, 10.w, 8.h),
        decoration: BoxDecoration(
          color: ColorsManager.white,
          boxShadow: [
            BoxShadow(
              color: ColorsManager.figmaDropShadow,
              offset: Offset(0, 4.h),
              blurRadius: 18.r,
              spreadRadius: 1.r,
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6.r),
                child: _buildCardPreview(material, index),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              material.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: ColorsManager.figmaTeal,
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w700,
                height: 1.18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardPreview(MaterialModel material, int index) {
    switch (material.kind) {
      case MaterialTypeKind.video:
        final ytThumb = material.youtubeThumbnailUrl;
        final fallbackAsset =
            _fallbackVideoThumbs[index % _fallbackVideoThumbs.length];
        return Stack(
          fit: StackFit.expand,
          children: [
            if (ytThumb != null)
              Image.network(
                ytThumb,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Image.asset(
                  fallbackAsset,
                  fit: BoxFit.cover,
                ),
              )
            else
              Image.asset(fallbackAsset, fit: BoxFit.cover),
            Center(
              child: Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  color: ColorsManager.black.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: ColorsManager.white,
                  size: 26.r,
                ),
              ),
            ),
            _buildKindBadge('Video', ColorsManager.figmaBlue),
          ],
        );

      case MaterialTypeKind.pdf:
        return Container(
          width: double.infinity,
          color: const Color(0xFFFDECEC),
          padding: EdgeInsets.all(10.r),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.picture_as_pdf_rounded,
                      color: const Color(0xFFD93025),
                      size: 46.r,
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'Open PDF',
                      style: TextStyle(
                        color: ColorsManager.figmaNavy,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              _buildKindBadge('PDF', const Color(0xFFD93025)),
            ],
          ),
        );

      case MaterialTypeKind.text:
        final snippet =
            (material.description != null && material.description!.isNotEmpty)
                ? material.description!
                : (material.body ?? 'Tap to read article');
        return Container(
          width: double.infinity,
          color: ColorsManager.figmaIceBlue,
          padding: EdgeInsets.fromLTRB(10.w, 26.h, 10.w, 8.h),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -20.h,
                left: -4.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: ColorsManager.figmaTeal,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    'Article',
                    style: TextStyle(
                      color: ColorsManager.white,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Center(
                child: Text(
                  snippet,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ColorsManager.figmaNavy,
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildKindBadge(String label, Color color) {
    return Positioned(
      left: 6.w,
      top: 6.h,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: ColorsManager.white,
            fontSize: 10.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
