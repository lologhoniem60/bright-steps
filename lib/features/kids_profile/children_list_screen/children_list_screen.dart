import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/prefs_manager/prefs_manager.dart';
import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../models/child_model.dart';
import '../kids_profile_service.dart';

class ChildrenListScreen extends StatefulWidget {
  const ChildrenListScreen({super.key});

  @override
  State<ChildrenListScreen> createState() => _ChildrenListScreenState();
}

class _ChildrenListScreenState extends State<ChildrenListScreen> {
  List<ChildModel> _children = const [];
  int? _selectedChildId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedChildId = PrefsManager.getChildId();
    _loadChildren();
  }

  Future<void> _loadChildren() async {
    final parentId = PrefsManager.getParentId();
    if (parentId == null) {
      if (mounted) {
        setState(() {
          _children = const [];
          _isLoading = false;
        });
      }
      return;
    }

    if (mounted && _children.isEmpty) {
      setState(() => _isLoading = true);
    }

    final children = await KidsProfileService.getChildrenByParent(parentId);
    if (!mounted) return;
    setState(() {
      _children = children;
      _selectedChildId = PrefsManager.getChildId();
      _isLoading = false;
    });
  }

  Future<void> _openChildProfile(ChildModel? child) async {
    await Navigator.pushNamed(
      context,
      Routes.kidsProfileRoute,
      arguments: child,
    );
    if (!mounted) return;
    await _loadChildren();
  }

  Future<void> _selectChild(ChildModel child) async {
    await KidsProfileService.selectChild(child);
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      Routes.homeRoute,
      (route) => false,
    );
  }

  Future<void> _confirmAndDeleteChild(ChildModel child) async {
    final displayName = (child.name != null && child.name!.trim().isNotEmpty)
        ? child.name!.trim()
        : StringsManager.childProfile;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Child Profile'),
        content: Text('Are you sure you want to delete $displayName?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final error = await KidsProfileService.deleteChild(child.childId);
    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Child profile deleted'),
        backgroundColor: Colors.green,
      ),
    );

    await _loadChildren();
    if (!mounted) return;
    if (_children.isEmpty) {
      await PrefsManager.clearChildData();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        Routes.kidsProfileRoute,
        (route) => false,
      );
      return;
    }
    if (_selectedChildId == null) {
      await KidsProfileService.selectChild(_children.first);
      if (mounted) {
        setState(() => _selectedChildId = _children.first.childId);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.white,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: ColorsManager.blue, size: 24.r),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          StringsManager.myChildren,
          style: TextStyle(
            color: ColorsManager.navy,
            fontWeight: FontWeight.w800,
            fontSize: 22.sp,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openChildProfile(null),
        backgroundColor: ColorsManager.navy,
        foregroundColor: ColorsManager.white,
        icon: Icon(Icons.add_rounded, size: 22.r),
        label: Text(
          StringsManager.addChild,
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15.sp),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadChildren,
                child: _children.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(height: 180.h),
                          Center(
                            child: Text(
                              StringsManager.noChildrenYet,
                              style: TextStyle(
                                color: ColorsManager.muted,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      )
                    : GridView.builder(
                        padding: EdgeInsets.fromLTRB(22.w, 18.h, 22.w, 108.h),
                        itemCount: _children.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 18.w,
                          mainAxisSpacing: 18.h,
                          childAspectRatio: 0.76,
                        ),
                        itemBuilder: (context, index) {
                          final child = _children[index];
                          final isSelected = child.childId == _selectedChildId;
                          final avatarAsset =
                              AssetsManager.assetFromAvatarId(child.avatarId);
                          final displayName =
                              (child.name != null && child.name!.trim().isNotEmpty)
                                  ? child.name!.trim()
                                  : StringsManager.childProfile;

                          return Column(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => _openChildProfile(child),
                                  child: Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: ColorsManager.paleBlue,
                                      borderRadius: BorderRadius.circular(22.r),
                                      border: Border.all(
                                        color: isSelected
                                            ? ColorsManager.blue
                                            : ColorsManager.border
                                                .withValues(alpha: 0.45),
                                        width: isSelected ? 2.2 : 1,
                                      ),
                                    ),
                                    child: Stack(
                                      children: [
                                        Center(
                                          child: Padding(
                                            padding: EdgeInsets.all(14.r),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                CircleAvatar(
                                                  radius: 46.r,
                                                  backgroundColor:
                                                      ColorsManager.white,
                                                  backgroundImage:
                                                      AssetImage(avatarAsset),
                                                ),
                                                SizedBox(height: 12.h),
                                                Text(
                                                  displayName,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    color: ColorsManager.navy,
                                                    fontSize: 16.sp,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          top: 4.h,
                                          right: 4.w,
                                          child: IconButton(
                                            onPressed: () =>
                                                _confirmAndDeleteChild(child),
                                            icon: Icon(
                                              Icons.delete_outline_rounded,
                                              color: Colors.red,
                                              size: 22.r,
                                            ),
                                            tooltip: 'Delete',
                                            padding: EdgeInsets.all(6.r),
                                            constraints: const BoxConstraints(),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 10.h),
                              SizedBox(
                                width: double.infinity,
                                height: 38.h,
                                child: isSelected
                                    ? const SizedBox.shrink()
                                    : FilledButton(
                                        onPressed: () => _selectChild(child),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: ColorsManager.blue,
                                          shape: const StadiumBorder(),
                                          padding: EdgeInsets.zero,
                                        ),
                                        child: Text(
                                          StringsManager.switchProfile,
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
      ),
    );
  }
}
