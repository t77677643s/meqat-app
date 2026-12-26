import 'dart:io';

import 'package:flutter/material.dart';

import '../core/theme.dart';

class WorkerAvatar extends StatelessWidget {
  final String name;
  final String? photoPath;
  final double radius;
  final bool showActiveDot;

  const WorkerAvatar({
    super.key,
    required this.name,
    this.photoPath,
    this.radius = 24,
    this.showActiveDot = false,
  });

  String _initials(String raw) {
    final parts = raw.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '؟';
    if (parts.length == 1) return parts.first.characters.first;
    return '${parts[0].characters.first} ${parts[1].characters.first}';
  }

  @override
  Widget build(BuildContext context) {
    final hasFile = photoPath != null &&
        photoPath!.isNotEmpty &&
        File(photoPath!).existsSync();

    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: MeqatColors.primary.withValues(alpha: 0.14),
      backgroundImage: hasFile ? FileImage(File(photoPath!)) : null,
      child: hasFile
          ? null
          : Text(
              _initials(name),
              style: TextStyle(
                fontSize: radius * 0.62,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
    );

    if (!showActiveDot) return avatar;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        PositionedDirectional(
          bottom: 0,
          end: 0,
          child: Container(
            width: radius * 0.56,
            height: radius * 0.56,
            decoration: BoxDecoration(
              color: MeqatColors.success,
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).cardColor,
                width: 2.2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
