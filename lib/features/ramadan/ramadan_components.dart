import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ramadan_config.dart';

// Native vector decoration: no image downloads or extra animation work.
class RamadanGarland extends StatelessWidget {
  const RamadanGarland({super.key, this.height = 46});
  final double height;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _GarlandPainter(Theme.of(context).colorScheme),
        ),
      ),
    ),
  );
}

class _GarlandPainter extends CustomPainter {
  _GarlandPainter(this.colors);
  final ColorScheme colors;
  @override
  void paint(Canvas canvas, Size size) {
    final gold = colors.secondary;
    final stroke = Paint()
      ..color = gold.withValues(alpha: .65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final wire = Path()
      ..moveTo(0, 3)
      ..quadraticBezierTo(size.width / 2, 24, size.width, 3);
    canvas.drawPath(wire, stroke);
    for (final (position, length) in [
      (.09, 14.0),
      (.28, 8.0),
      (.72, 8.0),
      (.91, 14.0),
    ]) {
      final x = size.width * position;
      final y = 3 + 42 * position * (1 - position);
      canvas.drawLine(Offset(x, y), Offset(x, y + length), stroke);
      final top = y + length;
      final lantern = Path()
        ..moveTo(x, top)
        ..lineTo(x + 6, top + 5)
        ..lineTo(x + 5, top + 16)
        ..lineTo(x, top + 20)
        ..lineTo(x - 5, top + 16)
        ..lineTo(x - 6, top + 5)
        ..close();
      canvas.drawPath(lantern, Paint()..color = gold.withValues(alpha: .22));
      canvas.drawPath(lantern, stroke);
      canvas.drawLine(Offset(x, top + 5), Offset(x, top + 16), stroke);
    }
    final center = Offset(size.width / 2, 25);
    final moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: center, radius: 10)),
      Path()..addOval(
        Rect.fromCircle(center: center + const Offset(5, -3), radius: 9),
      ),
    );
    canvas.drawPath(moon, Paint()..color = gold);
    for (final x in [size.width * .42, size.width * .58]) {
      final star = Path();
      for (var i = 0; i < 8; i++) {
        final angle = math.pi * i / 4;
        final radius = i.isEven ? 3.5 : 1.4;
        final point = Offset(
          x + math.cos(angle) * radius,
          17 + math.sin(angle) * radius,
        );
        if (i == 0) {
          star.moveTo(point.dx, point.dy);
        } else {
          star.lineTo(point.dx, point.dy);
        }
      }
      canvas.drawPath(star..close(), Paint()..color = gold);
    }
  }

  @override
  bool shouldRepaint(_GarlandPainter oldDelegate) =>
      oldDelegate.colors != colors;
}

class RamadanHomeDecoration extends ConsumerWidget {
  const RamadanHomeDecoration({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(ramadanFeaturesProvider).enabled
      ? const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: RamadanGarland(),
        )
      : const SizedBox.shrink();
}

class RamadanScaffold extends StatelessWidget {
  const RamadanScaffold({super.key, required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
    appBar: AppBar(
      title: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(44),
        child: RamadanGarland(height: 44),
      ),
    ),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: child,
        ),
      ),
    ),
  );
}

class RamadanPanel extends StatelessWidget {
  const RamadanPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: color ?? c.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.outlineVariant.withValues(alpha: .55)),
        boxShadow: [
          BoxShadow(
            color: c.shadow.withValues(alpha: .035),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class RamadanSectionHeading extends StatelessWidget {
  const RamadanSectionHeading({
    super.key,
    required this.title,
    required this.icon,
    this.subtitle,
  });
  final String title;
  final IconData icon;
  final String? subtitle;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: c.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: c.onPrimaryContainer, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: c.onSurface,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.6,
                    color: c.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class RamadanActionCard extends StatelessWidget {
  const RamadanActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.gold = false,
  });
  final String title, subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool gold;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: c.outlineVariant.withValues(alpha: .6)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: gold ? c.secondaryContainer : c.primaryContainer,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  icon,
                  color: gold ? c.onSecondaryContainer : c.onPrimaryContainer,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: c.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: c.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RamadanAdaptivePair extends StatelessWidget {
  const RamadanAdaptivePair({
    super.key,
    required this.first,
    required this.second,
  });
  final Widget first, second;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < 330 ||
          MediaQuery.textScalerOf(context).scale(14) > 19) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [first, const SizedBox(height: 12), second],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: first),
          const SizedBox(width: 12),
          Expanded(child: second),
        ],
      );
    },
  );
}

class RamadanNotice extends StatelessWidget {
  const RamadanNotice({super.key, required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => RamadanPanel(
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    padding: const EdgeInsets.all(14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 18,
          color: Theme.of(context).colorScheme.secondary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              height: 1.7,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    ),
  );
}
