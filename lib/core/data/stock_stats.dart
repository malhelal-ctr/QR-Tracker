import 'lid_forecast.dart';
import 'models.dart';

/// Stock balances and activity since the latest manual opening count.
class StockStats {
  const StockStats({
    required this.hasData,
    this.onHand = 0,
    this.unprintedOnHand = 0,
    this.printedOnHand = 0,
    this.latestProduction = 0,
    this.productionDate = '',
    this.usedSinceCount = 0,
    this.received = 0,
    this.wasted = 0,
    this.lastCount,
    this.daysOfCover,
    this.coverUntil,
    this.shortfall = 0,
    this.lowStock,
    this.forecast,
  });

  final bool hasData;
  final int onHand;
  final int unprintedOnHand;
  final int printedOnHand;
  final int latestProduction;
  final String productionDate;
  final int usedSinceCount;
  final int received;
  final int wasted;
  final StockMove? lastCount;
  final int? daysOfCover;
  final DateTime? coverUntil;
  final int shortfall;
  final int? lowStock;
  final LidForecast? forecast;

  StockStats withForecast(LidForecast forecast) => StockStats(
        hasData: hasData,
        onHand: onHand,
        unprintedOnHand: unprintedOnHand,
        printedOnHand: printedOnHand,
        latestProduction: latestProduction,
        productionDate: productionDate,
        usedSinceCount: usedSinceCount,
        received: received,
        wasted: wasted,
        lastCount: lastCount,
        daysOfCover: daysOfCover,
        coverUntil: coverUntil,
        shortfall: shortfall,
        lowStock: lowStock,
        forecast: forecast,
      );

  factory StockStats.compute({
    required List<StockMove> moves,
    Iterable<Day>? days,
    required int remainingCodes,
    int? avgDailyUse,
    int? lowStock,
    DateTime? now,
  }) {
    now ??= DateTime.now();
    final today = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final sorted = [...moves]..sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      return byDate == 0 ? a.ts.compareTo(b.ts) : byDate;
    });
    final openingIndex = sorted.lastIndexWhere((move) => move.type == StockMoveType.openingStock);
    if (openingIndex < 0 && days != null) {
      final legacyMoves = [...moves]..sort((a, b) => a.ts.compareTo(b.ts));
      var legacyOnHand = 0;
      var received = 0;
      var wasted = 0;
      StockMove? lastCount;
      for (final move in legacyMoves) {
        switch (move.type) {
          case StockMoveType.count:
            legacyOnHand = move.qty;
            received = 0;
            wasted = 0;
            lastCount = move;
            break;
          case StockMoveType.received:
            legacyOnHand += move.qty;
            received += move.qty;
            break;
          case StockMoveType.waste:
            legacyOnHand -= move.qty;
            wasted += move.qty;
            break;
          case StockMoveType.openingStock:
          case StockMoveType.printed:
          case StockMoveType.production:
            break;
        }
      }
      final start = lastCount ?? (legacyMoves.isEmpty ? null : legacyMoves.first);
      bool loggedAfter(Day day) => start != null && (day.counterAt != null ? day.counterAt! > start.ts : day.date.compareTo(start.date) >= 0);
      final used = days.where((day) => day.counter != null && loggedAfter(day)).fold<int>(0, (a, day) => a + day.counter!);
      legacyOnHand -= used;
      final daysOfCover = avgDailyUse != null && avgDailyUse > 0 ? (legacyOnHand / avgDailyUse).floor() : null;
      final todayDate = DateTime(now.year, now.month, now.day);
      return StockStats(
        hasData: legacyMoves.isNotEmpty,
        onHand: legacyOnHand,
        unprintedOnHand: legacyOnHand,
        usedSinceCount: used,
        received: received,
        wasted: wasted,
        lastCount: lastCount,
        daysOfCover: daysOfCover,
        coverUntil: daysOfCover == null || daysOfCover < 0 ? null : todayDate.add(Duration(days: daysOfCover)),
        shortfall: remainingCodes > legacyOnHand ? remainingCodes - legacyOnHand : 0,
        lowStock: lowStock,
      );
    }
    if (openingIndex < 0) {
      return StockStats(
        hasData: false,
        unprintedOnHand: 0,
        printedOnHand: 0,
        latestProduction: 0,
        productionDate: today,
        usedSinceCount: 0,
        lastCount: null,
        lowStock: lowStock,
      );
    }

    final opening = sorted[openingIndex];
    var unprinted = opening.unprintedQty ?? 0;
    var printed = opening.printedQty ?? 0;
    var used = 0;
    final productionByDate = <String, int>{};

    for (final move in sorted.skip(openingIndex + 1)) {
      switch (move.type) {
        case StockMoveType.printed:
          unprinted -= move.qty;
          printed += move.qty;
          break;
        case StockMoveType.production:
          printed -= move.qty;
          used += move.qty;
          productionByDate.update(move.date, (qty) => qty + move.qty, ifAbsent: () => move.qty);
          break;
        case StockMoveType.openingStock:
          unprinted = move.unprintedQty ?? 0;
          printed = move.printedQty ?? 0;
          used = 0;
          productionByDate.clear();
          break;
        case StockMoveType.received:
        case StockMoveType.waste:
        case StockMoveType.count:
          // Legacy stock movements are not part of the new three-value flow.
          break;
      }
    }

    final latestProductionDate = productionByDate.keys.toList()..sort();
    final latestDate = latestProductionDate.isEmpty ? today : latestProductionDate.last;

    return StockStats(
      hasData: true,
      onHand: unprinted + printed,
      unprintedOnHand: unprinted,
      printedOnHand: printed,
      latestProduction: productionByDate[latestDate] ?? 0,
      productionDate: latestDate,
      usedSinceCount: used,
      lastCount: opening,
      shortfall: remainingCodes > printed ? remainingCodes - printed : 0,
      lowStock: lowStock,
    );
  }

  bool get belowMinimum => lowStock != null && onHand <= lowStock!;
  bool get isLow => belowMinimum || (forecast?.needsOrder ?? false);
}
