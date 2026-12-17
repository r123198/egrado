import 'dart:math' as math;

import 'package:egrado/omr/sheet_layout.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Four boxes where the sheet's black corner squares should go, placed
/// like the squares on the printed page, so a lined-up sheet fills the
/// view. They turn green while a sheet is being read.
class Viewfinder extends StatelessWidget {
  const Viewfinder({super.key, required this.isLocked});

  /// A sheet is in view and being read: hold still.
  final bool isLocked;

  /// Room left around the page outline, in logical pixels.
  static const double _margin = Gap.m;

  /// Boxes are this many times a corner square's size, so the sheet need
  /// not be lined up exactly.
  static const double _boxScale = 4.4;

  /// Leaves room at the top for the instructions card.
  static const double _topRoom = 72;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final page = _pageRect(constraints.biggest);
        final mm = page.width / SheetLayout.pageWidth;
        final side = SheetLayout.markerSize * _boxScale * mm;
        final color = isLocked ? AppColors.correct : AppColors.surface;
        return IgnorePointer(
          child: Stack(
            children: [
              for (final c in SheetLayout.markerCenters)
                Positioned(
                  left: page.left + c.x * mm - side / 2,
                  top: page.top + c.y * mm - side / 2,
                  width: side,
                  height: side,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    decoration: BoxDecoration(
                      // A green tint as well as a green edge: easy to see
                      // from the corner of the eye.
                      color: isLocked
                          ? AppColors.correct.withValues(alpha: 0.3)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(side * 0.18),
                      border: Border.all(color: color, width: 5),
                      boxShadow: const [
                        // A dark halo keeps the box visible on white paper.
                        BoxShadow(color: Color(0x66000000), blurRadius: 3),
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

  /// The largest page-shaped area that fits below the instructions.
  static Rect _pageRect(Size box) {
    const ratio = SheetLayout.pageWidth / SheetLayout.pageHeight;
    final room = Size(
      math.max(0, box.width - 2 * _margin),
      math.max(0, box.height - _topRoom - 2 * _margin),
    );
    final width = math.min(room.width, room.height * ratio);
    final height = width / ratio;
    return Rect.fromLTWH(
      (box.width - width) / 2,
      _topRoom + _margin + (room.height - height) / 2,
      width,
      height,
    );
  }
}
