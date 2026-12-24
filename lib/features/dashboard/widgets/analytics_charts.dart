import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ss_admin_dashboard/features/dashboard/models/dashboard_analytics_model.dart';

const _chartInk = Color(0xFF172235);
const _chartMuted = Color(0xFF7B8798);
const _chartBorder = Color(0xFFE9EDF3);
const _chartBlue = Color(0xFF3867D6);

class AnalyticsPanel extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const AnalyticsPanel({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _chartBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _chartInk,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: const TextStyle(color: _chartMuted, fontSize: 11),
            ),
          ],
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class RegistrationLineChart extends StatelessWidget {
  final List<SeriesPoint> points;

  const RegistrationLineChart({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const _EmptyChart();

    final values = points.map((e) => e.count.toDouble()).toList();
    final maxValue = math.max(1.0, values.reduce(math.max));

    return SizedBox(
      height: 210,
      width: double.infinity,
      child: CustomPaint(
        painter: _LinePainter(values: values, maxValue: maxValue),
        child: Padding(
          padding: const EdgeInsets.only(top: 190),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _dateLabels(points),
          ),
        ),
      ),
    );
  }

  List<Widget> _dateLabels(List<SeriesPoint> values) {
    if (values.length <= 1) {
      return values.map((e) => _text(e.date)).toList();
    }

    final indexes = <int>{0, values.length ~/ 2, values.length - 1};
    return indexes.map((i) => _text(_shortDate(values[i].date))).toList();
  }

  Widget _text(String value) =>
      Text(value, style: const TextStyle(fontSize: 9, color: _chartMuted));

  String _shortDate(String value) {
    if (value.length >= 10) return value.substring(5, 10);
    return value;
  }
}

class _LinePainter extends CustomPainter {
  final List<double> values;
  final double maxValue;

  _LinePainter({required this.values, required this.maxValue});

  @override
  void paint(Canvas canvas, Size size) {
    const left = 30.0;
    const right = 8.0;
    const top = 8.0;
    const bottom = 28.0;

    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;
    final chartRect = Rect.fromLTWH(left, top, chartWidth, chartHeight);

    final gridPaint = Paint()
      ..color = _chartBorder
      ..strokeWidth = 1;

    final labelStyle = const TextStyle(fontSize: 9, color: _chartMuted);

    for (var i = 0; i <= 4; i++) {
      final y = top + chartHeight * i / 4;
      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );

      final value = (maxValue * (4 - i) / 4).round().toString();
      final tp = TextPainter(
        text: TextSpan(text: value, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    if (values.isEmpty) return;

    final path = Path();
    final fillPath = Path();

    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? left + chartWidth / 2
          : left + chartWidth * i / (values.length - 1);
      final y =
          top +
          chartHeight -
          (values[i] / maxValue).clamp(0.0, 1.0) * chartHeight;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, top + chartHeight);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    final lastX = values.length == 1
        ? left + chartWidth / 2
        : left + chartWidth;
    fillPath
      ..lineTo(lastX, top + chartHeight)
      ..close();

    final fillPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x333867D6), Color(0x003867D6)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(chartRect);

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = _chartBlue
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, linePaint);

    final pointPaint = Paint()..color = _chartBlue;
    final pointBorder = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? left + chartWidth / 2
          : left + chartWidth * i / (values.length - 1);
      final y =
          top +
          chartHeight -
          (values[i] / maxValue).clamp(0.0, 1.0) * chartHeight;

      canvas.drawCircle(Offset(x, y), 4, pointPaint);
      canvas.drawCircle(Offset(x, y), 4, pointBorder);
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.maxValue != maxValue;
}

class DistributionBarChart extends StatelessWidget {
  final List<DistributionPoint> points;

  const DistributionBarChart({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const _EmptyChart();

    final maxValue = math.max(1, points.map((e) => e.count).reduce(math.max));

    return Column(
      children: points.map((point) {
        final fraction = point.count / maxValue;
        return Padding(
          padding: const EdgeInsets.only(bottom: 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      point.label.replaceAll('_', ' '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: _chartInk,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    point.count.toString(),
                    style: const TextStyle(
                      fontSize: 11,
                      color: _chartMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: fraction.clamp(0.0, 1.0),
                  minHeight: 9,
                  backgroundColor: const Color(0xFFEDF1F7),
                  valueColor: const AlwaysStoppedAnimation(_chartBlue),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class StatusDonutChart extends StatelessWidget {
  final Map<String, int> values;

  const StatusDonutChart({super.key, required this.values});

  static const _colors = [
    Color(0xFF3867D6),
    Color(0xFF159A83),
    Color(0xFFD99432),
    Color(0xFF8E63CE),
    Color(0xFFCE7B43),
    Color(0xFF687386),
  ];

  @override
  Widget build(BuildContext context) {
    final entries = values.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = values.values.fold<int>(0, (sum, value) => sum + value);

    if (total == 0) return const _EmptyChart();

    return Column(
      children: [
        SizedBox(
          height: 150,
          width: 150,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(150, 150),
                painter: _DonutPainter(
                  values: entries.map((e) => e.value.toDouble()).toList(),
                  colors: _colors,
                  total: total.toDouble(),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    total.toString(),
                    style: const TextStyle(
                      fontSize: 23,
                      color: _chartInk,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Text(
                    'Total',
                    style: TextStyle(color: _chartMuted, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 14,
          runSpacing: 9,
          children: List.generate(entries.length, (i) {
            final entry = entries[i];
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: _colors[i % _colors.length],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${entry.key}: ${entry.value}',
                  style: const TextStyle(fontSize: 10, color: _chartMuted),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  final double total;

  _DonutPainter({
    required this.values,
    required this.colors,
    required this.total,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 15.0;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );

    final background = Paint()
      ..color = const Color(0xFFEDF1F7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    canvas.drawArc(rect, 0, math.pi * 2, false, background);

    var start = -math.pi / 2;

    for (var i = 0; i < values.length; i++) {
      final sweep = (values[i] / total) * math.pi * 2;
      final paint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.total != total;
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 150,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.insert_chart_outlined_rounded,
            size: 30,
            color: Color(0xFFB6BFCC),
          ),
          SizedBox(height: 8),
          Text(
            'No data available',
            style: TextStyle(fontSize: 11, color: _chartMuted),
          ),
        ],
      ),
    ),
  );
}
