import 'package:flutter/material.dart';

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
    if (_selectedChildId == null && _children.isNotEmpty) {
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
          icon: const Icon(Icons.arrow_back, color: ColorsManager.blue),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          StringsManager.myChildren,
          style: TextStyle(
            color: ColorsManager.navy,
            fontWeight: FontWeight.w800,
            fontSize: 20,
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
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          StringsManager.addChild,
          style: TextStyle(fontWeight: FontWeight.w700),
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
                        children: const [
                          SizedBox(height: 160),
                          Center(
                            child: Text(
                              StringsManager.noChildrenYet,
                              style: TextStyle(
                                color: ColorsManager.muted,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
                        itemCount: _children.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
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
                                      borderRadius: BorderRadius.circular(20),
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
                                            padding: const EdgeInsets.all(14),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                CircleAvatar(
                                                  radius: 40,
                                                  backgroundColor:
                                                      ColorsManager.white,
                                                  backgroundImage:
                                                      AssetImage(avatarAsset),
                                                ),
                                                const SizedBox(height: 10),
                                                Text(
                                                  displayName,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  textAlign: TextAlign.center,
                                                  style: const TextStyle(
                                                    color: ColorsManager.navy,
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          top: 2,
                                          right: 2,
                                          child: IconButton(
                                            onPressed: () =>
                                                _confirmAndDeleteChild(child),
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              color: Colors.red,
                                              size: 20,
                                            ),
                                            tooltip: 'Delete',
                                            padding: const EdgeInsets.all(6),
                                            constraints: const BoxConstraints(),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                height: 34,
                                child: isSelected
                                    ? const SizedBox.shrink()
                                    : FilledButton(
                                        onPressed: () => _selectChild(child),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: ColorsManager.blue,
                                          shape: const StadiumBorder(),
                                          padding: EdgeInsets.zero,
                                        ),
                                        child: const Text(
                                          StringsManager.switchProfile,
                                          style: TextStyle(
                                            fontSize: 13,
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
