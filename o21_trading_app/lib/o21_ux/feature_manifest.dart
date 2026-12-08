import 'package:flutter/material.dart';

/// UI navigation metadata only. It does not know how a feature is rendered.
@immutable
class O21FeatureDescriptor {
  const O21FeatureDescriptor({
    required this.id,
    required this.routePath,
    required this.title,
    required this.icon,
    required this.selectedIcon,
    required this.navigationOrder,
  });

  final String id;
  final String routePath;
  final String title;
  final IconData icon;
  final IconData selectedIcon;
  final int navigationOrder;
}
