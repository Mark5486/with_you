part of '../reader_view.dart';

class _ScanFrame extends StatelessWidget {
  const _ScanFrame();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Container(
        width: 280,
        height: 280,
        decoration: ShapeDecoration(
          shape: _ScanFrameBorder(
            color: theme.colorScheme.primary,
            cornerLength: AppSizes.scanFrameCornerLength,
            strokeWidth: AppSizes.scanFrameBorderWidth,
          ),
        ),
      ),
    );
  }
}

class _ScanFrameBorder extends OutlinedBorder {
  const _ScanFrameBorder({
    required this.color,
    required this.cornerLength,
    required this.strokeWidth,
  });

  final Color color;
  final double cornerLength;
  final double strokeWidth;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(strokeWidth);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRect(rect);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRect(rect);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round;

    final corners = <List<Offset>>[
      [
        rect.topLeft,
        Offset(rect.left + cornerLength, rect.top),
        rect.topLeft,
        Offset(rect.left, rect.top + cornerLength),
      ],
      [
        rect.topRight,
        Offset(rect.right - cornerLength, rect.top),
        rect.topRight,
        Offset(rect.right, rect.top + cornerLength),
      ],
      [
        rect.bottomLeft,
        Offset(rect.left + cornerLength, rect.bottom),
        rect.bottomLeft,
        Offset(rect.left, rect.bottom - cornerLength),
      ],
      [
        rect.bottomRight,
        Offset(rect.right - cornerLength, rect.bottom),
        rect.bottomRight,
        Offset(rect.right, rect.bottom - cornerLength),
      ],
    ];

    for (final corner in corners) {
      canvas
        ..drawLine(corner[0], corner[1], paint)
        ..drawLine(corner[0], corner[2], paint);
    }
  }

  @override
  ShapeBorder scale(double t) {
    return _ScanFrameBorder(
      color: color,
      cornerLength: cornerLength * t,
      strokeWidth: strokeWidth * t,
    );
  }

  @override
  OutlinedBorder copyWith({BorderSide? side}) {
    return _ScanFrameBorder(
      color: side?.color ?? color,
      cornerLength: cornerLength,
      strokeWidth: side?.width ?? strokeWidth,
    );
  }
}

class _HintChip extends StatelessWidget {
  const _HintChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.paddingMedium,
          vertical: AppSizes.paddingSmall,
        ),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(AppSizes.radiusCircular),
        ),
        child: Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}
