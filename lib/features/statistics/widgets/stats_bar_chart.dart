import 'dart:math' as math;
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/features/statistics/widgets/stats_figure_text.dart';
import 'package:trainlog_app/features/statistics/widgets/stats_unit_scale.dart';
import 'package:trainlog_app/utils/number_formatter.dart';

/// Horizontal proportional bar chart.
///
/// The item with the maximum total (past + future) spans 100% of the
/// available track width; every other bar scales down proportionally.
/// Bars are stacked: solid colour for past trips, lighter tint for future.
/// When [segments] is given, each bar is split into one coloured past/future
/// pair per segment, in list order.
///
/// Layout per row:
///   [icon]  Label name               value
///           [████████████░░░░░░░░░░░░░░░░░░]  ← bar below label+value
class StatsBarChart extends StatefulWidget {
  final Map<String, ({double past, double future})> stats;
  final List<Widget> images;
  final String Function(String key)? labelBuilder;
  final String baseUnit;
  final Map<UnitFactor, String>? unitsByFactor;

  /// Singular or plural base unit for a value (see [StatsUnitScale]).
  final String Function(double value)? baseUnitFor;
  final Color color;
  final List<Color>? colors;
  final InlineSpan? unitHelpTooltip;
  final String? otherLabel;
  /// Optional per-row split of the bar (e.g. one segment per vehicle type).
  /// Values must use the same unit as [stats].
  final List<List<StatsBarSegment>>? segments;

  const StatsBarChart({
    super.key,
    required this.stats,
    required this.images,
    required this.baseUnit,
    this.labelBuilder,
    this.unitsByFactor,
    this.baseUnitFor,
    this.color = Colors.blue,
    this.colors,
    this.unitHelpTooltip,
    this.otherLabel,
    this.segments,
  }) : assert(
          images.length == stats.length,
          'images.length must match stats.length',
        ),
        assert(
          segments == null || segments.length == stats.length,
          'segments.length must match stats.length',
        );

  @override
  State<StatsBarChart> createState() => _StatsBarChartState();
}

/// One coloured part of a bar: past in [color], future in a lighter tint.
typedef StatsBarSegment = ({Color color, double past, double future});

class _StatsBarChartState extends State<StatsBarChart> {
  late List<String> _keys;
  late List<String> _titles;
  late List<double> _rawPast;
  late List<double> _rawFuture;
  late List<double> _scaledPast;
  late List<double> _scaledFuture;
  late UnitFactor _factor;
  late StatsUnitScale _scale;

  @override
  void initState() {
    super.initState();
    _rebuild();
  }

  @override
  void didUpdateWidget(covariant StatsBarChart old) {
    super.didUpdateWidget(old);
    _rebuild();
  }

  void _rebuild() {
    final entries = widget.stats.entries.toList();
    _keys = [for (final e in entries) e.key];
    _titles = [
      for (final e in entries) widget.labelBuilder?.call(e.key) ?? e.key,
    ];
    _rawPast = [for (final e in entries) e.value.past];
    _rawFuture = [for (final e in entries) e.value.future];
    _applyScale();
  }

  void _applyScale() {
    final scale = StatsUnitScale(
      Iterable.generate(_rawPast.length, (i) => _rawPast[i] + _rawFuture[i]),
      baseUnit: widget.baseUnit,
      unitsByFactor: widget.unitsByFactor,
      baseUnitFor: widget.baseUnitFor,
    );
    _scale = scale;
    _factor = scale.factor;
    _scaledPast = _rawPast.map(_factor.apply).toList(growable: false);
    _scaledFuture = _rawFuture.map(_factor.apply).toList(growable: false);
  }

  Color _lighten(Color color, [double amount = 0.3]) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.stats.isEmpty) return const SizedBox.shrink();

    final n = widget.stats.length;
    final colors = widget.colors ?? List.generate(n, (_) => widget.color);

    final maxTotal = Iterable.generate(n)
        .map((i) => (_scaledPast[i] + _scaledFuture[i]).clamp(0.0, double.infinity))
        .fold(0.0, math.max);

    final monoStyle = AppTheme.monoFont.copyWith(
      fontSize: 13,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: Theme.of(context).colorScheme.onSurface,
    );

    // Unit label widget — with optional long-press tooltip
    // Figures in Space Mono, units in the interface font.
    final unitStyle = AppTheme.bodyFont.copyWith(
      fontSize: monoStyle.fontSize! + statsUnitSizeBoost,
      color: monoStyle.color,
      letterSpacing: 0,
    );

    Widget unitWidgetFor(String unitLabel) => widget.unitHelpTooltip != null
        ? Tooltip(
            triggerMode: TooltipTriggerMode.longPress,
            richMessage: TextSpan(children: [widget.unitHelpTooltip!]),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
            ),
            waitDuration: Duration.zero,
            showDuration: const Duration(seconds: 4),
            child: Text(
              unitLabel,
              style: unitStyle.copyWith(
                color: Theme.of(context).colorScheme.primary,
                decoration: TextDecoration.underline,
                decorationStyle: TextDecorationStyle.dotted,
              ),
            ),
          )
        : Text(unitLabel, style: unitStyle);

    return ListView.separated(
      padding: EdgeInsetsGeometry.only(bottom: 8),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: n,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, i) {
        final past = _scaledPast[i];
        final future = _scaledFuture[i];
        final color = colors[i];
        // Fractions of the track; scaling cancels out so raw values are fine.
        final rawMax = maxTotal * _factor.multiplier;
        double fraction(double v) => rawMax > 0 ? (v / rawMax).clamp(0.0, 1.0) : 0.0;
        final parts = <({Color color, double fraction})>[
          for (final s in widget.segments?[i] ??
              [(color: color, past: _rawPast[i], future: _rawFuture[i])]) ...[
            (color: s.color, fraction: fraction(s.past)),
            (color: _lighten(s.color), fraction: fraction(s.future)),
          ],
        ];

        final pastStr = formatNumber(context, past, noDecimal: past == past.truncateToDouble());
        final futureStr = formatNumber(context, future, noDecimal: future == future.truncateToDouble());
        final hasFuture = future > 0;
        // The unit follows the past part ("5,420 km + 30"), unless there is
        // nothing but future ("0 + 830 km"). It agrees with the figure it
        // follows.
        final unitAfterFuture = hasFuture && past == 0;
        final unitLabel = _scale.unitFor(unitAfterFuture ? future : past);

        return _BarRow(
          image: widget.images[i],
          label: _titles[i],
          parts: parts,
          hasFuture: hasFuture,
          unitAfterFuture: unitAfterFuture,
          pastStr: pastStr,
          futureStr: futureStr,
          unitLabel: unitLabel,
          unitWidget: unitWidgetFor(unitLabel),
          monoStyle: monoStyle,
        );
      },
    );
  }
}

class _BarRow extends StatelessWidget {
  final Widget image;
  final String label;
  final List<({Color color, double fraction})> parts;
  final bool hasFuture;

  /// The unit goes after the future part instead of the past one.
  final bool unitAfterFuture;
  final String pastStr;
  final String futureStr;
  final String unitLabel;
  final Widget unitWidget;
  final TextStyle monoStyle;

  const _BarRow({
    required this.image,
    required this.label,
    required this.parts,
    required this.hasFuture,
    required this.unitAfterFuture,
    required this.pastStr,
    required this.futureStr,
    required this.unitLabel,
    required this.unitWidget,
    required this.monoStyle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.black.withValues(alpha: 0.07);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left icon (40 px wide, vertically centred with the text row)
        SizedBox(
          width: 40,
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Center(child: image),
          ),
        ),
        const SizedBox(width: 8),
        // Right column: [label + value on same row] then bar below
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Label + value on same line
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Value: "5,420 km" or, with future trips, "5,420 km + 30":
                  // the unit after the past part. With future trips only,
                  // "0 + 830 km": the unit after the part that counts.
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(pastStr, style: monoStyle),
                      if (!unitAfterFuture) ...[
                        const SizedBox(width: 4),
                        unitWidget,
                      ],
                      if (hasFuture) ...[
                        const SizedBox(width: 6),
                        Text(
                          '+ $futureStr',
                          style: monoStyle.copyWith(
                            fontSize: 11,
                            color: monoStyle.color?.withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                      if (unitAfterFuture) ...[
                        const SizedBox(width: 4),
                        unitWidget,
                      ],
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 5),
              // Proportional bar track
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SizedBox(
                  height: 7,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final trackW = constraints.maxWidth;
                      return Stack(
                        children: [
                          Container(width: trackW, color: trackColor),
                          Row(
                            children: [
                              for (final p in parts)
                                if (p.fraction > 0)
                                  Container(width: trackW * p.fraction, color: p.color),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
