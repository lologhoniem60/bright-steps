import 'package:flutter/material.dart';

import '../../../core/prefs_manager/prefs_manager.dart';
import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../models/child_model.dart';
import '../kids_profile_service.dart';

class SelectChildScreen extends StatefulWidget {
  const SelectChildScreen({super.key, this.initialChildren});

  final List<ChildModel>? initialChildren;

  @override
  State<SelectChildScreen> createState() => _SelectChildScreenState();
}

class _SelectChildScreenState extends State<SelectChildScreen> {
  List<ChildModel> _children = const [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialChildren != null && widget.initialChildren!.isNotEmpty) {
      _children = widget.initialChildren!;
    } else {
      _loadChildren();
    }
  }

  Future<void> _loadChildren() async {
    final parentId = PrefsManager.getParentId();
    if (parentId == null) return;

    setState(() => _isLoading = true);
    final children = await KidsProfileService.getChildrenByParent(parentId);
    if (!mounted) return;
    setState(() {
      _children = children;
      _isLoading = false;
    });
  }

  Future<void> _selectAndEnter(ChildModel child) async {
    await KidsProfileService.selectChild(child);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, Routes.homeRoute);
  }

  Future<void> _addChild() async {
    await Navigator.pushNamed(context, Routes.kidsProfileRoute);
    if (!mounted) return;
    await _loadChildren();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.white,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addChild,
        backgroundColor: ColorsManager.navy,
        foregroundColor: ColorsManager.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          StringsManager.addChild,
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Image.asset(AssetsManager.appLogo, height: 48),
              const SizedBox(height: 20),
              const Text(
                StringsManager.selectChild,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ColorsManager.navy,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                StringsManager.selectChildSubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ColorsManager.sky,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 28),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : GridView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: _children.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.92,
                        ),
                        itemBuilder: (context, index) {
                          final child = _children[index];
                          final avatarAsset =
                              AssetsManager.assetFromAvatarId(child.avatarId);
                          final displayName =
                              (child.name != null && child.name!.trim().isNotEmpty)
                                  ? child.name!.trim()
                                  : StringsManager.childProfile;

                          return GestureDetector(
                            onTap: () => _selectAndEnter(child),
                            child: Container(
                              decoration: BoxDecoration(
                                color: ColorsManager.paleBlue,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: ColorsManager.border
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircleAvatar(
                                    radius: 44,
                                    backgroundColor: ColorsManager.white,
                                    backgroundImage: AssetImage(avatarAsset),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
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
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
