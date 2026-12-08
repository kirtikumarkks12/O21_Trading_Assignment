import 'package:flutter/material.dart';

import 'feature_manifest.dart';
import 'feature_registry.dart';

class O21AppShell extends StatelessWidget {
  const O21AppShell({
    super.key,
    required this.registry,
    required this.activeFeature,
    required this.child,
  });

  final O21FeatureRegistry registry;
  final O21FeatureDescriptor activeFeature;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final selectedIndex = registry.descriptors.indexOf(activeFeature);
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'O21 MARKETS',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 1.2,
                color: Color(0xFF657387),
              ),
            ),
            Text(
              activeFeature.title,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 18),
            child: CircleAvatar(
              radius: 17,
              child: Icon(Icons.person_outline, size: 19),
            ),
          ),
        ],
      ),
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => Navigator.of(
          context,
        ).pushReplacementNamed(registry.descriptors[index].routePath),
        destinations: [
          for (final feature in registry.descriptors)
            NavigationDestination(
              icon: Icon(feature.icon),
              selectedIcon: Icon(feature.selectedIcon),
              label: feature.title,
            ),
        ],
      ),
    );
  }
}
