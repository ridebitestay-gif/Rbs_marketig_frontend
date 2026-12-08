import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ChartBarDatum {
  const ChartBarDatum({
    required this.label,
    required this.total,
    required this.answered,
    required this.interested,
  });

  final String label;
  final double total;
  final double answered;
  final double interested;
}

class ResponsiveBarChart extends StatelessWidget {
  const ResponsiveBarChart({super.key, required this.data, this.height = 220});

  final List<ChartBarDatum> data;
  final double height;

  @override
  Widget build(BuildContext context) {
    final maxVal = data.fold<double>(
      1,
      (prev, item) => math.max(prev, item.total),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: const [
            _LegendItem(color: Color(0xFF93C5FD), label: 'Total Calls'),
            _LegendItem(color: AppColors.primary, label: 'Answered'),
            _LegendItem(color: AppColors.success, label: 'Interested Leads'),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: height,
          child: CustomPaint(
            painter: _BarChartPainter(data: data, maxVal: maxVal),
            child: const SizedBox.expand(),
          ),
        ),
      ],
    );
  }
}

class _BarChartPainter extends CustomPainter {
  const _BarChartPainter({required this.data, required this.maxVal});

  final List<ChartBarDatum> data;
  final double maxVal;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    const bottomLabelSpace = 24.0;
    const topSpace = 14.0;
    final chartHeight = size.height - bottomLabelSpace - topSpace;
    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;

    // 4 horizontal gridlines
    for (var i = 0; i <= 4; i++) {
      final y = topSpace + (chartHeight / 4) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final slotWidth = size.width / data.length;
    final barGroupWidth = (slotWidth * 0.66).clamp(18.0, 56.0);
    final singleBarWidth = (barGroupWidth - 6) / 3;

    for (var i = 0; i < data.length; i++) {
      final d = data[i];
      final centerX = slotWidth * i + slotWidth / 2;
      final startX = centerX - barGroupWidth / 2;
      final baseY = topSpace + chartHeight;

      _drawBar(
        canvas,
        x: startX,
        width: singleBarWidth,
        baseY: baseY,
        h: (d.total / maxVal) * chartHeight,
        color: const Color(0xFF93C5FD),
      );
      _drawBar(
        canvas,
        x: startX + singleBarWidth + 3,
        width: singleBarWidth,
        baseY: baseY,
        h: (d.answered / maxVal) * chartHeight,
        color: AppColors.primary,
      );
      _drawBar(
        canvas,
        x: startX + (singleBarWidth + 3) * 2,
        width: singleBarWidth,
        baseY: baseY,
        h: (d.interested / maxVal) * chartHeight,
        color: AppColors.success,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: d.label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: slotWidth);
      tp.paint(canvas, Offset(centerX - tp.width / 2, baseY + 6));
    }
  }

  void _drawBar(
    Canvas canvas, {
    required double x,
    required double width,
    required double baseY,
    required double h,
    required Color color,
  }) {
    final safeH = h.clamp(2.0, baseY);
    final rrect = RRect.fromRectAndCorners(
      Rect.fromLTWH(x, baseY - safeH, width, safeH),
      topLeft: const Radius.circular(4),
      topRight: const Radius.circular(4),
    );
    canvas.drawRRect(rrect, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.maxVal != maxVal;
}

class DonutSegment {
  const DonutSegment({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;
}

class ResponsiveDonutChart extends StatelessWidget {
  const ResponsiveDonutChart({
    super.key,
    required this.segments,
    required this.centerValue,
    required this.centerLabel,
  });

  final List<DonutSegment> segments;
  final String centerValue;
  final String centerLabel;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 340;
        final chartWidget = SizedBox(
          width: 150,
          height: 150,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(150, 150),
                painter: _DonutPainter(segments: segments),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    centerValue,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    centerLabel,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );

        final legendWidget = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final s in segments)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: s.color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '${s.label}: ${s.value.toInt()}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );

        if (compact) {
          return Column(
            children: [chartWidget, const SizedBox(height: 14), legendWidget],
          );
        }

        return Row(
          children: [
            chartWidget,
            const SizedBox(width: 22),
            Expanded(child: legendWidget),
          ],
        );
      },
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.segments});

  final List<DonutSegment> segments;

  @override
  void paint(Canvas canvas, Size size) {
    final total = segments.fold<double>(0, (s, e) => s + e.value);
    final rect = Rect.fromLTWH(10, 10, size.width - 20, size.height - 20);
    if (total <= 0) {
      canvas.drawArc(
        rect,
        0,
        math.pi * 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 20
          ..color = AppColors.border,
      );
      return;
    }

    var startAngle = -math.pi / 2;
    for (final s in segments) {
      final sweep = (s.value / total) * math.pi * 2;
      canvas.drawArc(
        rect,
        startAngle,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 20
          ..strokeCap = StrokeCap.butt
          ..color = s.color,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.segments != segments;
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
