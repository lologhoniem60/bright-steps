import 'package:flutter/material.dart';

import '../../../models/doctor_model.dart';

class DoctorAvatarImage extends StatelessWidget {
  const DoctorAvatarImage({
    super.key,
    required this.doctor,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final DoctorModel doctor;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final url = doctor.resolvedPhotoUrl;
    if (url != null) {
      return Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => Image.asset(
          doctor.avatarAsset,
          width: width,
          height: height,
          fit: fit,
        ),
      );
    }
    return Image.asset(
      doctor.avatarAsset,
      width: width,
      height: height,
      fit: fit,
    );
  }
}
