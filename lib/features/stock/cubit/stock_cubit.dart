import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/data/models.dart';
import '../../../core/data/repository_listener.dart';
import '../../../core/data/tracker_repository.dart';
import '../model/stock_state.dart';

class StockCubit extends Cubit<StockState> with RepositoryListener {
  StockCubit(this._repository) : super(_read(_repository, StockState(stats: _repository.stock, history: const [], type: StockMoveType.openingStock, date: DateTime.now()))) {
    listenTo(_repository, () => emit(_read(_repository, state)));
  }

  final TrackerRepository _repository;

  static StockState _read(TrackerRepository repository, StockState state) => state.copyWith(
        stats: repository.stock,
        history: repository.stockMoves.reversed.toList(),
      );

  void setType(StockMoveType type) => emit(state.copyWith(type: type));

  void setDate(DateTime date) => emit(state.copyWith(date: date));

  /// Adds the form entry. Returns an error message, or null when saved.
  Future<String?> add({required String quantity, required String unprinted, required String printed}) async {
    if (state.type == StockMoveType.openingStock) {
      final unprintedQty = int.tryParse(unprinted.trim());
      final printedQty = int.tryParse(printed.trim());
      if (unprintedQty == null || printedQty == null || unprintedQty < 0 || printedQty < 0) return 'Enter both stock counts';
      await _repository.addStockMove(
        state.type,
        0,
        state.date,
        unprintedQty: unprintedQty,
        printedQty: printedQty,
      );
      return null;
    }

    final qty = int.tryParse(quantity.trim());
    if (qty == null || qty <= 0) return 'Enter a quantity greater than zero';
    await _repository.addStockMove(state.type, qty, state.date);
    return null;
  }

  Future<void> delete(int ts) => _repository.deleteStockMove(ts);

}
