import 'package:flutter/foundation.dart';

import '../core/utils/app_exception.dart';
import '../core/utils/report_builder.dart';
import '../models/report_data.dart';
import '../repositories/report_repository.dart';

/// Loads the sales report for the chosen period.
class ReportProvider extends ChangeNotifier {
  ReportProvider(this._repository);

  final ReportRepository _repository;

  ReportPeriod period = ReportPeriod.week;
  SalesReport? report;
  bool isLoading = true;
  String? error;

  Future<void> load([ReportPeriod? newPeriod]) async {
    if (newPeriod != null) period = newPeriod;
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final DateTime now = DateTime.now();
      final DateTime since =
          DateTime(now.year, now.month, now.day - (period.days - 1));
      final salesRows = await _repository.getSalesRows(since);
      final itemRows = await _repository.getItemRows(since);
      report = ReportBuilder.build(
        today: now,
        days: period.days,
        salesRows: salesRows,
        itemRows: itemRows,
      );
    } catch (e) {
      debugPrint('Could not build report: $e');
      error = friendlyError(e);
    }
    isLoading = false;
    notifyListeners();
  }
}
