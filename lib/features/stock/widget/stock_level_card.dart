import 'package:flutter/material.dart';

import '../../../core/data/stock_stats.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_widgets.dart';

/// The three stock values used in the daily workflow.
class StockLevelCard extends StatelessWidget {
  const StockLevelCard({super.key, required this.stats});

  final StockStats stats;

  @override
  Widget build(BuildContext context) => Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('Lid stock', icon: Icons.inventory_2_outlined),
            if (!stats.hasData)
              Text('Enter your current unprinted and printed stock to start.', style: sans(14, color: C.onVariant))
            else ...[
              Row(
                children: [
                  Expanded(
                    child: Metric(
                      label: 'Unprinted stock',
                      value: fmt(stats.unprintedOnHand),
                      unit: 'lids',
                    ),
                  ),
                  SizedBox(width: 12.r),
                  Expanded(
                    child: Metric(
                      label: 'Printed QR stock',
                      value: fmt(stats.printedOnHand),
                      unit: 'lids',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.r),
              Tile(
                color: C.low,
                child: Row(
                  children: [
                    Icon(Icons.factory_outlined, size: 20.r, color: C.warning),
                    SizedBox(width: 10.r),
                    Expanded(
                      child: Text(
                        stats.latestProduction == 0 ? 'No production recorded yet' : 'Latest production',
                        style: sans(14, color: C.onVariant),
                      ),
                    ),
                    if (stats.latestProduction > 0) ...[
                      Text(fmt(stats.latestProduction), style: mono(20, weight: FontWeight.w700)),
                      SizedBox(width: 8.r),
                      Text(fmtDay(stats.productionDate), style: mono(12, color: C.onVariant)),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      );
}
