import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../core/resources/colors_manager.dart';
import '../../../../../models/material_model.dart';

class MaterialReaderSheet extends StatelessWidget {
  const MaterialReaderSheet({
    super.key,
    required this.material,
    required this.conditionLabel,
  });

  final MaterialModel material;
  final String conditionLabel;

  @override
  Widget build(BuildContext context) {
    final content = (material.body != null && material.body!.isNotEmpty)
        ? material.body!
        : (material.description ?? 'No content available.');

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: ColorsManager.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
          ),
          child: Column(
            children: [
              SizedBox(height: 10.h),
              Container(
                width: 44.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: ColorsManager.figmaSlotHeader,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 14.h, 12.w, 8.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8.w,
                            runSpacing: 6.h,
                            children: [
                              _buildBadge(conditionLabel),
                              _buildBadge('Ages ${material.ageGroup}'),
                              _buildBadge('Article'),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            material.title,
                            style: TextStyle(
                              color: ColorsManager.figmaNavy,
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w800,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.close_rounded,
                        color: ColorsManager.figmaNavy,
                        size: 24.r,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 28.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (material.description != null &&
                          material.description!.isNotEmpty &&
                          material.body != null &&
                          material.body!.isNotEmpty) ...[
                        Text(
                          material.description!,
                          style: TextStyle(
                            color: ColorsManager.figmaTeal,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            height: 1.45,
                          ),
                        ),
                        SizedBox(height: 14.h),
                      ],
                      Text(
                        content,
                        style: TextStyle(
                          color: ColorsManager.figmaNavy,
                          fontSize: 15.5.sp,
                          fontWeight: FontWeight.w500,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBadge(String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: ColorsManager.figmaIceBlue,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorsManager.figmaTeal, width: 0.8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: ColorsManager.figmaNavy,
          fontSize: 11.5.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
