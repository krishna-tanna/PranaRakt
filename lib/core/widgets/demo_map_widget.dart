import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';

class DemoMapPin {
  const DemoMapPin({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.xFactor,
    required this.yFactor,
    required this.type,
    this.badgeText,
  });

  final String id;
  final String title;
  final String subtitle;
  final double xFactor; // 0.1 to 0.9
  final double yFactor; // 0.1 to 0.9
  final DemoPinType type;
  final String? badgeText;
}

enum DemoPinType { hospital, donor, camp, center }

/// Self-contained interactive demo map requiring zero external API keys.
/// Shows approximate privacy zones for donors and verified locations for hospitals/camps.
class DemoMapWidget extends StatefulWidget {
  const DemoMapWidget({
    super.key,
    required this.pins,
    this.radiusKm = 6.0,
    this.cityLabel = 'Rajkot, Gujarat (Demo Map)',
    this.height = 240,
  });

  final List<DemoMapPin> pins;
  final double radiusKm;
  final String cityLabel;
  final double height;

  @override
  State<DemoMapWidget> createState() => _DemoMapWidgetState();
}

class _DemoMapWidgetState extends State<DemoMapWidget> {
  DemoMapPin? _selected;

  @override
  void initState() {
    super.initState();
    if (widget.pins.isNotEmpty) {
      _selected = widget.pins.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: widget.height,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E222A) : const Color(0xFFF0F2F5),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.border,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                return Stack(
                  children: [
                    CustomPaint(
                      size: Size(w, h),
                      painter: _GridMapPainter(
                        isDark: isDark,
                        radiusFraction:
                            (widget.radiusKm / 20.0).clamp(0.22, 0.44),
                      ),
                    ),
                    // Top label
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.black.withValues(alpha: 0.72)
                              : Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.map_outlined,
                              size: 14,
                              color: AppColors.primaryRed,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${widget.cityLabel} • ${widget.radiusKm.toStringAsFixed(0)} km zone',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Pins
                    for (final pin in widget.pins)
                      Positioned(
                        left: (pin.xFactor * w) - 18,
                        top: (pin.yFactor * h) - 18,
                        child: GestureDetector(
                          onTap: () => setState(() => _selected = pin),
                          child: _PinBubble(
                            pin: pin,
                            isSelected: _selected?.id == pin.id,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
        if (_selected != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurfaceElevated : AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _iconFor(_selected!.type),
                  color: _colorFor(_selected!.type),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selected!.title,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        _selected!.subtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (_selected!.badgeText != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softRed,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _selected!.badgeText!,
                      style: const TextStyle(
                        color: AppColors.primaryRed,
                        fontWeight: FontWeight.w700,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  IconData _iconFor(DemoPinType t) {
    switch (t) {
      case DemoPinType.hospital:
        return Icons.local_hospital_rounded;
      case DemoPinType.donor:
        return Icons.volunteer_activism_rounded;
      case DemoPinType.camp:
        return Icons.event_available_rounded;
      case DemoPinType.center:
        return Icons.my_location_rounded;
    }
  }

  Color _colorFor(DemoPinType t) {
    switch (t) {
      case DemoPinType.hospital:
        return AppColors.primaryRed;
      case DemoPinType.donor:
        return AppColors.success;
      case DemoPinType.camp:
        return AppColors.info;
      case DemoPinType.center:
        return AppColors.darkRed;
    }
  }
}

class _PinBubble extends StatelessWidget {
  const _PinBubble({required this.pin, required this.isSelected});

  final DemoMapPin pin;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final IconData icon;
    switch (pin.type) {
      case DemoPinType.hospital:
        bg = AppColors.primaryRed;
        icon = Icons.local_hospital_rounded;
      case DemoPinType.donor:
        bg = AppColors.success;
        icon = Icons.person_pin_circle_rounded;
      case DemoPinType.camp:
        bg = AppColors.info;
        icon = Icons.campaign_rounded;
      case DemoPinType.center:
        bg = AppColors.nearBlack;
        icon = Icons.my_location_rounded;
    }

    return AnimatedScale(
      scale: isSelected ? 1.18 : 1.0,
      duration: const Duration(milliseconds: 180),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: isSelected ? 2.5 : 1.5),
          boxShadow: [
            BoxShadow(
              color: bg.withValues(alpha: 0.35),
              blurRadius: 8,
            ),
          ],
        ),
        child: Icon(icon, size: 16, color: Colors.white),
      ),
    );
  }
}

class _GridMapPainter extends CustomPainter {
  _GridMapPainter({required this.isDark, required this.radiusFraction});

  final bool isDark;
  final double radiusFraction;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.black.withValues(alpha: 0.05)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 32) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Stylized Gujarat city arterial roads
    final roadPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.12)
          : Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(0, size.height * 0.45),
      Offset(size.width, size.height * 0.55),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.48, 0),
      Offset(size.width * 0.52, size.height),
      roadPaint,
    );

    // Matching radius circle
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final radius = size.shortestSide * radiusFraction;
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = AppColors.primaryRed.withValues(alpha: 0.10),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.primaryRed.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _GridMapPainter oldDelegate) =>
      oldDelegate.radiusFraction != radiusFraction || oldDelegate.isDark != isDark;
}
