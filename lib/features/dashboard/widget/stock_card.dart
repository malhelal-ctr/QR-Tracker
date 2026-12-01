import 'package:flutter/material.dart';
import '../../../core/data/stock_stats.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_widgets.dart';

/// Compact lid stock summary with a link to the Stock tab.
class StockCard extends StatelessWidget {
  const StockCard({super.key, required this.stock, required this.onOpen});

  final StockStats stock;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final s = stock;
    return Panel(
      color: s.isLow ? C.dangerContainer.withValues(alpha: 0.35) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'Lid stock',
            icon: Icons.inventory_2_outlined,
            color: s.isLow ? C.danger : C.primary,
            trailing: !s.hasData
                ? null
                : s.isLow
                    ? const Pill('LOW STOCK', kind: PillKind.danger, icon: Icons.warning_amber_rounded)
                    : const Pill('IN STOCK', kind: PillKind.success),
          ),
          if (!s.hasData)
            Text('Not tracked yet. Enter your unprinted and printed stock to start.', style: sans(14, color: C.onVariant))
          else ...[
            Pair(
              Metric(label: 'Unprinted', value: fmt(s.unprintedOnHand), unit: 'lids'),
              Metric(label: 'Printed QR', value: fmt(s.printedOnHand), unit: 'lids'),
            ),
            SizedBox(height: 8.r),
            Text(
              s.latestProduction == 0 ? 'No production recorded yet' : 'Latest production: ${fmt(s.latestProduction)} containers · ${fmtDay(s.productionDate)}',
              style: sans(13, color: C.onVariant),
            ),
          ],
          SizedBox(height: 12.r),
          BigButton(
            label: s.hasData ? 'Open stock' : 'Enter starting stock',
            icon: Icons.inventory_2_outlined,
            style: BigButtonStyle.tonal,
            height: 52.r,
            onPressed: onOpen,
          ),
        ],
      ),
    );
  }
}
