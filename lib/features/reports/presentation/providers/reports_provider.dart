import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/reports_models.dart';
import '../../domain/repositories/reports_repository.dart';

export '../../data/models/reports_models.dart';

final reportsRepositoryProvider = Provider((ref) => ReportsRepository());

class ReportsState {
  final String startDate;
  final String endDate;
  final bool isLoading;
  final bool hideZeroRows;
  final int plSelectedTab;
  final int bsSelectedTab;
  final Set<String> expandedSections;
  final ProfitLossReportModel? profitLoss;
  final BalanceSheetReportModel? balanceSheet;

  const ReportsState({
    this.startDate = '01/04/2026',
    this.endDate = '16/12/2026',
    this.isLoading = false,
    this.hideZeroRows = false,
    this.plSelectedTab = 0,
    this.bsSelectedTab = 0,
    this.expandedSections = const {
      'capital_account',
      'current_liabilities',
      'outstanding_expenses',
      'other_liabilities',
      'current_assets',
    },
    this.profitLoss,
    this.balanceSheet,
  });

  ReportsState copyWith({
    String? startDate,
    String? endDate,
    bool? isLoading,
    bool? hideZeroRows,
    int? plSelectedTab,
    int? bsSelectedTab,
    Set<String>? expandedSections,
    ProfitLossReportModel? profitLoss,
    BalanceSheetReportModel? balanceSheet,
  }) {
    return ReportsState(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isLoading: isLoading ?? this.isLoading,
      hideZeroRows: hideZeroRows ?? this.hideZeroRows,
      plSelectedTab: plSelectedTab ?? this.plSelectedTab,
      bsSelectedTab: bsSelectedTab ?? this.bsSelectedTab,
      expandedSections: expandedSections ?? this.expandedSections,
      profitLoss: profitLoss ?? this.profitLoss,
      balanceSheet: balanceSheet ?? this.balanceSheet,
    );
  }
}

class ReportsNotifier extends StateNotifier<ReportsState> {
  final ReportsRepository _repository;

  ReportsNotifier(this._repository) : super(const ReportsState()) {
    loadReports();
  }

  Future<void> loadReports() async {
    state = state.copyWith(isLoading: true);
    final pl = await _repository.fetchProfitLossReport(
      startDate: state.startDate,
      endDate: state.endDate,
    );
    final bs = await _repository.fetchBalanceSheetReport(
      startDate: state.startDate,
      endDate: state.endDate,
    );
    state = state.copyWith(
      isLoading: false,
      profitLoss: pl,
      balanceSheet: bs,
    );
  }

  Future<void> setDateRange(String start, String end) async {
    state = state.copyWith(startDate: start, endDate: end);
    await loadReports();
  }

  void setPlTab(int index) {
    state = state.copyWith(plSelectedTab: index);
  }

  void setBsTab(int index) {
    state = state.copyWith(bsSelectedTab: index);
  }

  void toggleHideZeroRows() {
    state = state.copyWith(hideZeroRows: !state.hideZeroRows);
  }

  void toggleSection(String sectionId) {
    final next = Set<String>.from(state.expandedSections);
    if (next.contains(sectionId)) {
      next.remove(sectionId);
    } else {
      next.add(sectionId);
    }
    state = state.copyWith(expandedSections: next);
  }

  void setAllExpandedForCurrentTab(bool expand) {
    final bs = state.balanceSheet;
    if (bs == null) return;
    final sections = state.bsSelectedTab == 0
        ? bs.liabilitiesSections
        : bs.assetsSections;
    final next = Set<String>.from(state.expandedSections);
    for (final s in sections) {
      if (expand) {
        next.add(s.id);
      } else {
        next.remove(s.id);
      }
    }
    state = state.copyWith(expandedSections: next);
  }
}

final reportsNotifierProvider =
    StateNotifierProvider<ReportsNotifier, ReportsState>((ref) {
  return ReportsNotifier(ref.watch(reportsRepositoryProvider));
});
