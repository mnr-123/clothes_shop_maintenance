import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import 'app_card.dart';

/// A simple bar chart on a white card, built from plain containers.
/// The last bar is highlighted. Only every [labelEvery]-th label is shown,
/// so a 30-day chart does not get crowded.
class BarChartCard extends StatelessWidget {
  const BarChartCard({
    super.key,
    required this.values,
    required this.labels,
    this.labelEvery = 1,
  });

  final List<double> values;
  final List<String> labels;
  final int labelEvery;

  @override
  Widget build(BuildContext context) {
    final double maxValue = values.isEmpty
        ? 0
        : values.reduce((a, b) => a > b ? a : b);
    final int lastIndex = values.length - 1;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      child: SizedBox(
        height: 140,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (int i = 0; i < values.length; i++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: values.length > 10 ? 1.5 : 4,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        height: maxValue > 0
                            ? 4 + 100 * (values[i] / maxValue)
                            : 4,
                        decoration: BoxDecoration(
                          color: i == lastIndex
                              ? AppColors.accent
                              : AppColors.primary.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 14,
                        child: (i % labelEvery == 0 || i == lastIndex)
                            ? Text(
                                labels[i],
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.visible,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textSecondary,
                                ),
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
