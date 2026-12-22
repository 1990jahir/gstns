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

  // TDS Reports State (Payable & Receivable)
  final int tdsSelectedTab;
  final String tdsStartDate;
  final String tdsEndDate;
  final String? tdsSelectedParty;
  final String? tdsSelectedSection;
  final List<TdsReportEntryModel> tdsEntries;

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
    this.tdsSelectedTab = 0,
    this.tdsStartDate = '01/12/2026',
    this.tdsEndDate = '16/12/2026',
    this.tdsSelectedParty,
    this.tdsSelectedSection,
    this.tdsEntries = const [],
  });

  static const List<String> tdsSectionsList = [
    'All Sections',
    'UNDER SECTION 194Q - Purchase of Goods',
    'UNDER SECTION 194C - Contractors',
    'UNDER SECTION 194J - Professional Fees',
    'UNDER SECTION 194H - Commission',
    'UNDER SECTION 194I - Rent',
    'UNDER SECTION 194A - Interest',
  ];

  bool get hasTdsFilters =>
      (tdsSelectedParty != null && tdsSelectedParty != 'All Parties') ||
      (tdsSelectedSection != null && tdsSelectedSection != 'All Sections') ||
      tdsStartDate != '01/12/2026' ||
      tdsEndDate != '16/12/2026';

  DateTime? _parseDmy(String dmy) {
    final parts = dmy.split('/');
    if (parts.length != 3) return null;
    final d = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final y = int.tryParse(parts[2]);
    if (d == null || m == null || y == null) return null;
    return DateTime(y, m, d);
  }

  List<String> get tdsPartyOptions {
    final activeType =
        tdsSelectedTab == 0 ? TdsType.payable : TdsType.receivable;
    final names = tdsEntries
        .where((e) => e.type == activeType)
        .map((e) => e.partyName)
        .toSet()
        .toList()
      ..sort();
    return ['All Parties', ...names];
  }

  List<TdsReportEntryModel> get filteredTdsEntries {
    final activeType =
        tdsSelectedTab == 0 ? TdsType.payable : TdsType.receivable;
    final start = _parseDmy(tdsStartDate);
    final end = _parseDmy(tdsEndDate);

    return tdsEntries.where((entry) {
      if (entry.type != activeType) return false;
      if (tdsSelectedParty != null &&
          tdsSelectedParty != 'All Parties' &&
          entry.partyName != tdsSelectedParty) {
        return false;
      }
      if (tdsSelectedSection != null &&
          tdsSelectedSection != 'All Sections' &&
          entry.section != tdsSelectedSection) {
        return false;
      }
      final entryDate = _parseDmy(entry.date);
      if (start != null && entryDate != null && entryDate.isBefore(start)) {
        return false;
      }
      if (end != null && entryDate != null && entryDate.isAfter(end)) {
        return false;
      }
      return true;
    }).toList();
  }

  TdsReportSummary get tdsSummary {
    double pending = 0;
    double deposited = 0;
    double receivable = 0;
    for (final e in tdsEntries) {
      if (e.type == TdsType.payable) {
        if (e.status == 'Deposited') {
          deposited += e.tdsAmount;
        } else {
          pending += e.tdsAmount;
        }
      } else {
        receivable += e.tdsAmount;
      }
    }
    return TdsReportSummary(
      payablePending: pending,
      payableDeposited: deposited,
      receivableAdvanceTax: receivable,
    );
  }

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
    int? tdsSelectedTab,
    String? tdsStartDate,
    String? tdsEndDate,
    Object? tdsSelectedParty = _sentinel,
    Object? tdsSelectedSection = _sentinel,
    List<TdsReportEntryModel>? tdsEntries,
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
      tdsSelectedTab: tdsSelectedTab ?? this.tdsSelectedTab,
      tdsStartDate: tdsStartDate ?? this.tdsStartDate,
      tdsEndDate: tdsEndDate ?? this.tdsEndDate,
      tdsSelectedParty: tdsSelectedParty == _sentinel
          ? this.tdsSelectedParty
          : tdsSelectedParty as String?,
      tdsSelectedSection: tdsSelectedSection == _sentinel
          ? this.tdsSelectedSection
          : tdsSelectedSection as String?,
      tdsEntries: tdsEntries ?? this.tdsEntries,
    );
  }
}

const Object _sentinel = Object();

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
    final tds = await _repository.fetchTdsRecords();
    state = state.copyWith(
      isLoading: false,
      profitLoss: pl,
      balanceSheet: bs,
      tdsEntries: tds,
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

  // TDS Actions
  void setTdsTab(int index) {
    state = state.copyWith(
      tdsSelectedTab: index,
      tdsSelectedParty: null,
    );
  }

  void setTdsDateRange(String start, String end) {
    state = state.copyWith(tdsStartDate: start, tdsEndDate: end);
  }

  void setTdsParty(String? party) {
    state = state.copyWith(
      tdsSelectedParty: party == 'All Parties' ? null : party,
    );
  }

  void setTdsSection(String? section) {
    state = state.copyWith(
      tdsSelectedSection: section == 'All Sections' ? null : section,
    );
  }

  void resetTdsFilters() {
    state = state.copyWith(
      tdsStartDate: '01/12/2026',
      tdsEndDate: '16/12/2026',
      tdsSelectedParty: null,
      tdsSelectedSection: null,
    );
  }
}

final reportsNotifierProvider =
    StateNotifierProvider<ReportsNotifier, ReportsState>((ref) {
  return ReportsNotifier(ref.watch(reportsRepositoryProvider));
});
