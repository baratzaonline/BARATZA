import 'package:flutter/material.dart';

import '../data/crops.dart';

/// Círculo de color con el emoji del cultivo.
class CropBadge extends StatelessWidget {
  const CropBadge({super.key, required this.crop, this.radius = 18});

  final Crop crop;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: Color(crop.color).withAlpha(70),
      child: Text(crop.emoji, style: TextStyle(fontSize: radius)),
    );
  }
}
