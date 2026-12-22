import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_context_holder.dart';
import '../../../../core/router/app_router.dart';
import '../../data/models/dashboard_api_models.dart';
import '../../data/models/dashboard_models.dart';
import '../../domain/repositories/dashboard_repository.dart';

export '../../data/models/dashboard_api_models.dart';
export '../../data/models/dashboard_models.dart';

final dashboardRepositoryProvider = Provider((ref) => DashboardRepository());

/// Comprehensive State for Dashboard (supporting both live Apidog APIs and offline fallback).
class DashboardState {
  final String selectedFY;
  final String selectedIncomeExpensePeriod;
  final IncomeExpenseModel incomeExpenseData;
  final String selectedOverviewPeriod;
  final Map<String, OverviewMetricItem> overviewMetrics;
  final String selectedFlowRange;
  final FlowDetailModel flowDetail;
  final List<String> flowMonths;
  final List<double> flowSalePoints;
  final List<double> flowPurchasePoints;
  final List<double> flowCreditPoints;
  final List<RecentActivityItemDto> recentActivities;
  final String activeMenu;
  final bool isSyncing;
  final bool isUsingFallback;
  final String? statusMessage;

  DashboardState({
    this.selectedFY = 'FY 2026-27',
    this.selectedIncomeExpensePeriod = 'This Month',
    required this.incomeExpenseData,
    this.selectedOverviewPeriod = 'This FY',
    required this.overviewMetrics,
    this.selectedFlowRange = '12M',
    required this.flowDetail,
    required this.flowMonths,
    required this.flowSalePoints,
    required this.flowPurchasePoints,
    required this.flowCreditPoints,
    this.recentActivities = const [],
    this.activeMenu = 'Dashboard',
    this.isSyncing = false,
    this.isUsingFallback = true,
    this.statusMessage,
  });

  DashboardState copyWith({
    String? selectedFY,
    String? selectedIncomeExpensePeriod,
    IncomeExpenseModel? incomeExpenseData,
    String? selectedOverviewPeriod,
    Map<String, OverviewMetricItem>? overviewMetrics,
    String? selectedFlowRange,
    FlowDetailModel? flowDetail,
    List<String>? flowMonths,
    List<double>? flowSalePoints,
    List<double>? flowPurchasePoints,
    List<double>? flowCreditPoints,
    List<RecentActivityItemDto>? recentActivities,
    String? activeMenu,
    bool? isSyncing,
    bool? isUsingFallback,
    String? statusMessage,
  }) {
    return DashboardState(
      selectedFY: selectedFY ?? this.selectedFY,
      selectedIncomeExpensePeriod: selectedIncomeExpensePeriod ?? this.selectedIncomeExpensePeriod,
      incomeExpenseData: incomeExpenseData ?? this.incomeExpenseData,
      selectedOverviewPeriod: selectedOverviewPeriod ?? this.selectedOverviewPeriod,
      overviewMetrics: overviewMetrics ?? this.overviewMetrics,
      selectedFlowRange: selectedFlowRange ?? this.selectedFlowRange,
      flowDetail: flowDetail ?? this.flowDetail,
      flowMonths: flowMonths ?? this.flowMonths,
      flowSalePoints: flowSalePoints ?? this.flowSalePoints,
      flowPurchasePoints: flowPurchasePoints ?? this.flowPurchasePoints,
      flowCreditPoints: flowCreditPoints ?? this.flowCreditPoints,
      recentActivities: recentActivities ?? this.recentActivities,
      activeMenu: activeMenu ?? this.activeMenu,
      isSyncing: isSyncing ?? this.isSyncing,
      isUsingFallback: isUsingFallback ?? this.isUsingFallback,
      statusMessage: statusMessage ?? this.statusMessage,
    );
  }
}

/// Notifier orchestrating live Apidog Dashboard APIs with automatic fallback datasets.
class DashboardNotifier extends StateNotifier<DashboardState> {
  final DashboardRepository _repository;

  DashboardNotifier(this._repository) : super(_initialState) {
    // Trigger initial silent live sync without delaying first paint.
    refreshAll();
  }

  static final DashboardState _initialState = DashboardState(
    selectedFY: 'FY 2026-27',
    selectedIncomeExpensePeriod: 'This Month',
    incomeExpenseData: const IncomeExpenseModel(
      period: 'This Month',
      profitMargin: '39.81%',
      totalIncome: '₹ 6,85,000.00',
      totalExpense: '₹ 4,12,300.00',
      incomeRatio: 1.0,
      expenseRatio: 0.60,
    ),
    selectedOverviewPeriod: 'This FY',
    overviewMetrics: {
      'tax': const OverviewMetricItem(
        title: 'Tax Invoices',
        amount: '₹2.98 Cr',
        count: '1,142 Invoices',
        trend: '12.8% vs last month',
        isPositive: true,
        sparklinePoints: [0.2, 0.4, 0.35, 0.7, 0.6, 0.85, 0.8],
      ),
      'eway': const OverviewMetricItem(
        title: 'E-Way Bills',
        amount: '₹1.86 Cr',
        count: '412 Bills',
        trend: '8.1% vs last month',
        isPositive: true,
        sparklinePoints: [0.15, 0.3, 0.5, 0.4, 0.65, 0.6, 0.75],
      ),
      'purchase': const OverviewMetricItem(
        title: 'Purchase\nInvoices',
        amount: '₹2.12 Cr',
        count: '806 Invoices',
        trend: '3.7% vs last month',
        isPositive: false,
        sparklinePoints: [0.5, 0.3, 0.45, 0.25, 0.4, 0.3, 0.2],
      ),
      'credit': const OverviewMetricItem(
        title: 'Credit Notes',
        amount: '₹11.84 L',
        count: '57 Notes',
        trend: '8.4% vs last month',
        isPositive: true,
        sparklinePoints: [0.2, 0.35, 0.3, 0.6, 0.5, 0.8, 0.75],
      ),
    },
    selectedFlowRange: '12M',
    flowDetail: const FlowDetailModel(
      periodLabel: 'Oct 2026',
      profitBadge: 'Profit 40.13%',
      saleAmount: '₹ 48,62,000.00',
      purchaseAmount: '₹ 29,47,000.00',
      creditNoteAmount: '₹ 1,84,000.00',
      grossProfitAmount: '₹ 19,51,000.00',
    ),
    flowMonths: const ['Dec', 'Feb', 'Apr', 'Jun', 'Aug', 'Oct'],
    flowSalePoints: const [0.45, 0.40, 0.65, 0.60, 0.75, 0.90],
    flowPurchasePoints: const [0.25, 0.35, 0.32, 0.48, 0.42, 0.55],
    flowCreditPoints: const [0.08, 0.10, 0.09, 0.12, 0.11, 0.10],
  );

  /// Syncs Overview, Chart, Income-vs-Expense, and Recent Activity in parallel cleanly.
  Future<void> refreshAll() async {
    state = state.copyWith(isSyncing: true);
    final fy = state.selectedFY;
    final iePeriod = _mapPeriodQuery(state.selectedIncomeExpensePeriod);
    final rangeQuery = _mapRangeQuery(state.selectedFlowRange);

    final results = await Future.wait([
      _repository.getOverview(financialYear: fy),
      _repository.getIncomeExpense(period: iePeriod, financialYear: fy),
      _repository.getChart(range: rangeQuery, financialYear: fy),
      _repository.getRecentActivity(financialYear: fy, perPage: 10),
    ]);

    final overviewRes = results[0] as dynamic;
    final ieRes = results[1] as dynamic;
    final chartRes = results[2] as dynamic;
    final activityRes = results[3] as dynamic;

    var nextState = state.copyWith(isSyncing: false);
    var anyLive = false;

    if (overviewRes.isSuccess && !overviewRes.isFallback && overviewRes.data != null) {
      final dto = overviewRes.data as DashboardOverviewDto;
      nextState = nextState.copyWith(overviewMetrics: dto.toMetricsMap());
      anyLive = true;
    }

    if (ieRes.isSuccess && !ieRes.isFallback && ieRes.data != null) {
      final dto = ieRes.data as DashboardIncomeExpenseDto;
      nextState = nextState.copyWith(
        incomeExpenseData: dto.toIncomeExpenseModel(state.selectedIncomeExpensePeriod),
      );
      anyLive = true;
    }

    if (chartRes.isSuccess && !chartRes.isFallback && chartRes.data != null) {
      final mapped = (chartRes.data as DashboardChartDto).toPresentationData();
      nextState = nextState.copyWith(
        flowMonths: mapped.months,
        flowSalePoints: mapped.salePoints,
        flowPurchasePoints: mapped.purchasePoints,
        flowCreditPoints: mapped.creditPoints,
        flowDetail: mapped.detail,
      );
      anyLive = true;
    }

    if (activityRes.isSuccess && activityRes.data != null) {
      nextState = nextState.copyWith(
        recentActivities: activityRes.data as List<RecentActivityItemDto>,
      );
      if (!activityRes.isFallback) anyLive = true;
    }

    state = nextState.copyWith(
      isUsingFallback: !anyLive,
      statusMessage: anyLive ? overviewRes.message : activityRes.message,
    );
  }

  /// Change Financial Year Dropdown
  void setFY(String fy) {
    ApiContextHolder.instance.setFinancialYear(fy);

    if (fy == 'FY 2025-26') {
      state = state.copyWith(
        selectedFY: fy,
        incomeExpenseData: const IncomeExpenseModel(
          period: 'This Month',
          profitMargin: '36.40%',
          totalIncome: '₹ 5,90,000.00',
          totalExpense: '₹ 3,75,000.00',
          incomeRatio: 0.85,
          expenseRatio: 0.55,
        ),
        overviewMetrics: {
          'tax': const OverviewMetricItem(
            title: 'Tax Invoices',
            amount: '₹2.45 Cr',
            count: '984 Invoices',
            trend: '10.2% vs prev FY',
            isPositive: true,
            sparklinePoints: [0.3, 0.45, 0.4, 0.6, 0.55, 0.75, 0.7],
          ),
          'eway': const OverviewMetricItem(
            title: 'E-Way Bills',
            amount: '₹1.50 Cr',
            count: '365 Bills',
            trend: '7.5% vs prev FY',
            isPositive: true,
            sparklinePoints: [0.2, 0.35, 0.4, 0.5, 0.55, 0.6, 0.65],
          ),
          'purchase': const OverviewMetricItem(
            title: 'Purchase\nInvoices',
            amount: '₹1.80 Cr',
            count: '720 Invoices',
            trend: '4.2% vs prev FY',
            isPositive: false,
            sparklinePoints: [0.4, 0.35, 0.4, 0.3, 0.35, 0.3, 0.25],
          ),
          'credit': const OverviewMetricItem(
            title: 'Credit Notes',
            amount: '₹9.60 L',
            count: '48 Notes',
            trend: '6.8% vs prev FY',
            isPositive: true,
            sparklinePoints: [0.15, 0.25, 0.3, 0.45, 0.5, 0.6, 0.55],
          ),
        },
      );
    } else if (fy == 'FY 2024-25') {
      state = state.copyWith(
        selectedFY: fy,
        incomeExpenseData: const IncomeExpenseModel(
          period: 'This Month',
          profitMargin: '34.10%',
          totalIncome: '₹ 4,80,000.00',
          totalExpense: '₹ 3,16,000.00',
          incomeRatio: 0.70,
          expenseRatio: 0.46,
        ),
        overviewMetrics: {
          'tax': const OverviewMetricItem(
            title: 'Tax Invoices',
            amount: '₹1.95 Cr',
            count: '780 Invoices',
            trend: '8.4% vs prev FY',
            isPositive: true,
            sparklinePoints: [0.25, 0.35, 0.4, 0.5, 0.6, 0.65, 0.6],
          ),
          'eway': const OverviewMetricItem(
            title: 'E-Way Bills',
            amount: '₹1.20 Cr',
            count: '290 Bills',
            trend: '5.8% vs prev FY',
            isPositive: true,
            sparklinePoints: [0.15, 0.25, 0.3, 0.4, 0.45, 0.5, 0.55],
          ),
          'purchase': const OverviewMetricItem(
            title: 'Purchase\nInvoices',
            amount: '₹1.45 Cr',
            count: '590 Invoices',
            trend: '2.9% vs prev FY',
            isPositive: false,
            sparklinePoints: [0.35, 0.3, 0.35, 0.25, 0.3, 0.25, 0.2],
          ),
          'credit': const OverviewMetricItem(
            title: 'Credit Notes',
            amount: '₹7.20 L',
            count: '36 Notes',
            trend: '5.1% vs prev FY',
            isPositive: true,
            sparklinePoints: [0.1, 0.2, 0.25, 0.35, 0.4, 0.45, 0.4],
          ),
        },
      );
    } else {
      state = state.copyWith(
        selectedFY: fy,
        incomeExpenseData: _initialState.incomeExpenseData,
        overviewMetrics: _initialState.overviewMetrics,
      );
    }

    refreshAll();
  }

  /// Change Income vs Expense Period Dropdown
  Future<void> setIncomeExpensePeriod(String period) async {
    if (period == 'Last Month') {
      state = state.copyWith(
        selectedIncomeExpensePeriod: period,
        incomeExpenseData: const IncomeExpenseModel(
          period: 'Last Month',
          profitMargin: '42.15%',
          totalIncome: '₹ 7,40,000.00',
          totalExpense: '₹ 4,28,000.00',
          incomeRatio: 1.0,
          expenseRatio: 0.58,
        ),
      );
    } else if (period == 'This Quarter') {
      state = state.copyWith(
        selectedIncomeExpensePeriod: period,
        incomeExpenseData: const IncomeExpenseModel(
          period: 'This Quarter',
          profitMargin: '38.45%',
          totalIncome: '₹ 21,50,000.00',
          totalExpense: '₹ 13,24,000.00',
          incomeRatio: 1.0,
          expenseRatio: 0.62,
        ),
      );
    } else if (period == 'This Financial Year') {
      state = state.copyWith(
        selectedIncomeExpensePeriod: period,
        incomeExpenseData: const IncomeExpenseModel(
          period: 'This Financial Year',
          profitMargin: '40.50%',
          totalIncome: '₹ 84,20,000.00',
          totalExpense: '₹ 50,10,000.00',
          incomeRatio: 1.0,
          expenseRatio: 0.59,
        ),
      );
    } else {
      state = state.copyWith(
        selectedIncomeExpensePeriod: period,
        incomeExpenseData: const IncomeExpenseModel(
          period: 'This Month',
          profitMargin: '39.81%',
          totalIncome: '₹ 6,85,000.00',
          totalExpense: '₹ 4,12,300.00',
          incomeRatio: 1.0,
          expenseRatio: 0.60,
        ),
      );
    }

    final live = await _repository.getIncomeExpense(
      period: _mapPeriodQuery(period),
      financialYear: state.selectedFY,
    );
    if (live.isSuccess && !live.isFallback && live.data != null) {
      state = state.copyWith(
        incomeExpenseData: live.data!.toIncomeExpenseModel(period),
        isUsingFallback: false,
        statusMessage: live.message,
      );
    }
  }

  /// Change Overview Period Dropdown
  Future<void> setOverviewPeriod(String period) async {
    if (period == 'This Quarter') {
      state = state.copyWith(
        selectedOverviewPeriod: period,
        overviewMetrics: {
          'tax': const OverviewMetricItem(
            title: 'Tax Invoices',
            amount: '₹82.40 L',
            count: '320 Invoices',
            trend: '9.4% vs last qtr',
            isPositive: true,
            sparklinePoints: [0.3, 0.5, 0.4, 0.7, 0.65, 0.8, 0.75],
          ),
          'eway': const OverviewMetricItem(
            title: 'E-Way Bills',
            amount: '₹54.10 L',
            count: '115 Bills',
            trend: '6.2% vs last qtr',
            isPositive: true,
            sparklinePoints: [0.2, 0.4, 0.45, 0.5, 0.6, 0.65, 0.7],
          ),
          'purchase': const OverviewMetricItem(
            title: 'Purchase\nInvoices',
            amount: '₹59.80 L',
            count: '210 Invoices',
            trend: '2.1% vs last qtr',
            isPositive: false,
            sparklinePoints: [0.45, 0.35, 0.4, 0.3, 0.35, 0.25, 0.2],
          ),
          'credit': const OverviewMetricItem(
            title: 'Credit Notes',
            amount: '₹3.45 L',
            count: '18 Notes',
            trend: '5.5% vs last qtr',
            isPositive: true,
            sparklinePoints: [0.15, 0.3, 0.35, 0.5, 0.55, 0.7, 0.65],
          ),
        },
      );
    } else if (period == 'This Month') {
      state = state.copyWith(
        selectedOverviewPeriod: period,
        overviewMetrics: {
          'tax': const OverviewMetricItem(
            title: 'Tax Invoices',
            amount: '₹28.50 L',
            count: '105 Invoices',
            trend: '14.2% vs last mo',
            isPositive: true,
            sparklinePoints: [0.15, 0.35, 0.3, 0.65, 0.6, 0.8, 0.85],
          ),
          'eway': const OverviewMetricItem(
            title: 'E-Way Bills',
            amount: '₹18.20 L',
            count: '42 Bills',
            trend: '11.0% vs last mo',
            isPositive: true,
            sparklinePoints: [0.1, 0.25, 0.4, 0.35, 0.6, 0.55, 0.7],
          ),
          'purchase': const OverviewMetricItem(
            title: 'Purchase\nInvoices',
            amount: '₹20.10 L',
            count: '74 Invoices',
            trend: '4.5% vs last mo',
            isPositive: false,
            sparklinePoints: [0.5, 0.3, 0.4, 0.25, 0.35, 0.25, 0.15],
          ),
          'credit': const OverviewMetricItem(
            title: 'Credit Notes',
            amount: '₹1.20 L',
            count: '6 Notes',
            trend: '12.0% vs last mo',
            isPositive: true,
            sparklinePoints: [0.2, 0.3, 0.35, 0.55, 0.5, 0.75, 0.7],
          ),
        },
      );
    } else if (period == 'Last FY') {
      state = state.copyWith(
        selectedOverviewPeriod: period,
        overviewMetrics: {
          'tax': const OverviewMetricItem(
            title: 'Tax Invoices',
            amount: '₹2.45 Cr',
            count: '980 Invoices',
            trend: '18.5% growth',
            isPositive: true,
            sparklinePoints: [0.2, 0.35, 0.4, 0.55, 0.5, 0.7, 0.65],
          ),
          'eway': const OverviewMetricItem(
            title: 'E-Way Bills',
            amount: '₹1.52 Cr',
            count: '360 Bills',
            trend: '12.4% growth',
            isPositive: true,
            sparklinePoints: [0.15, 0.25, 0.35, 0.45, 0.5, 0.55, 0.6],
          ),
          'purchase': const OverviewMetricItem(
            title: 'Purchase\nInvoices',
            amount: '₹1.85 Cr',
            count: '710 Invoices',
            trend: '5.8% increase',
            isPositive: false,
            sparklinePoints: [0.4, 0.35, 0.4, 0.3, 0.35, 0.3, 0.25],
          ),
          'credit': const OverviewMetricItem(
            title: 'Credit Notes',
            amount: '₹9.50 L',
            count: '48 Notes',
            trend: '9.1% growth',
            isPositive: true,
            sparklinePoints: [0.1, 0.2, 0.3, 0.4, 0.45, 0.55, 0.5],
          ),
        },
      );
    } else {
      state = state.copyWith(
        selectedOverviewPeriod: period,
        overviewMetrics: _initialState.overviewMetrics,
      );
    }

    final live = await _repository.getOverview(financialYear: state.selectedFY);
    if (live.isSuccess && !live.isFallback && live.data != null) {
      state = state.copyWith(
        overviewMetrics: live.data!.toMetricsMap(),
        isUsingFallback: false,
        statusMessage: live.message,
      );
    }
  }

  /// Change Flow Range (12M, 6M, 3M, 7D)
  Future<void> setFlowRange(String range) async {
    if (range == '6M') {
      state = state.copyWith(
        selectedFlowRange: range,
        flowMonths: const ['May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct'],
        flowSalePoints: const [0.55, 0.50, 0.68, 0.72, 0.80, 0.92],
        flowPurchasePoints: const [0.35, 0.42, 0.38, 0.45, 0.48, 0.56],
        flowCreditPoints: const [0.10, 0.12, 0.08, 0.11, 0.10, 0.09],
        flowDetail: const FlowDetailModel(
          periodLabel: 'Last 6 Months',
          profitBadge: 'Profit 41.50%',
          saleAmount: '₹ 28,40,000.00',
          purchaseAmount: '₹ 16,60,000.00',
          creditNoteAmount: '₹ 95,000.00',
          grossProfitAmount: '₹ 11,80,000.00',
        ),
      );
    } else if (range == '3M') {
      state = state.copyWith(
        selectedFlowRange: range,
        flowMonths: const ['Aug', 'Sep', 'Oct'],
        flowSalePoints: const [0.60, 0.75, 0.90],
        flowPurchasePoints: const [0.40, 0.48, 0.55],
        flowCreditPoints: const [0.09, 0.12, 0.10],
        flowDetail: const FlowDetailModel(
          periodLabel: 'Last 3 Months',
          profitBadge: 'Profit 38.90%',
          saleAmount: '₹ 14,80,000.00',
          purchaseAmount: '₹ 9,05,000.00',
          creditNoteAmount: '₹ 52,000.00',
          grossProfitAmount: '₹ 5,75,000.00',
        ),
      );
    } else if (range == '7D') {
      state = state.copyWith(
        selectedFlowRange: range,
        flowMonths: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
        flowSalePoints: const [0.35, 0.50, 0.45, 0.70, 0.85, 0.65, 0.78],
        flowPurchasePoints: const [0.20, 0.32, 0.28, 0.42, 0.50, 0.38, 0.45],
        flowCreditPoints: const [0.05, 0.08, 0.04, 0.09, 0.06, 0.07, 0.05],
        flowDetail: const FlowDetailModel(
          periodLabel: 'Past 7 Days',
          profitBadge: 'Profit 43.20%',
          saleAmount: '₹ 3,45,000.00',
          purchaseAmount: '₹ 1,95,000.00',
          creditNoteAmount: '₹ 12,500.00',
          grossProfitAmount: '₹ 1,50,000.00',
        ),
      );
    } else {
      state = state.copyWith(
        selectedFlowRange: range,
        flowMonths: _initialState.flowMonths,
        flowSalePoints: _initialState.flowSalePoints,
        flowPurchasePoints: _initialState.flowPurchasePoints,
        flowCreditPoints: _initialState.flowCreditPoints,
        flowDetail: _initialState.flowDetail,
      );
    }

    final live = await _repository.getChart(
      range: _mapRangeQuery(range),
      financialYear: state.selectedFY,
    );
    if (live.isSuccess && !live.isFallback && live.data != null) {
      final mapped = live.data!.toPresentationData();
      state = state.copyWith(
        flowMonths: mapped.months,
        flowSalePoints: mapped.salePoints,
        flowPurchasePoints: mapped.purchasePoints,
        flowCreditPoints: mapped.creditPoints,
        flowDetail: mapped.detail,
        isUsingFallback: false,
        statusMessage: live.message,
      );
    }
  }

  void setActiveMenu(String menu) {
    state = state.copyWith(activeMenu: menu);
  }

  String _mapPeriodQuery(String uiPeriod) {
    switch (uiPeriod) {
      case 'Last Month':
        return 'last_month';
      case 'This Quarter':
        return 'this_quarter';
      case 'This Financial Year':
        return 'this_fy';
      default:
        return 'this_month';
    }
  }

  String _mapRangeQuery(String uiRange) {
    switch (uiRange) {
      case '7D':
        return '7d';
      case '3M':
        return '3m';
      case '6M':
        return '6m';
      default:
        return '12m';
    }
  }
}

final dashboardNotifierProvider = StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  final repository = ref.watch(dashboardRepositoryProvider);
  return DashboardNotifier(repository);
});

class DashboardNotificationsNotifier extends StateNotifier<List<DashboardNotificationItem>> {
  DashboardNotificationsNotifier() : super(_defaultNotifications);

  static const List<DashboardNotificationItem> _defaultNotifications = [
    DashboardNotificationItem(
      id: 'notif-1',
      title: 'GSTR-1 Filing Reminder',
      message: 'Nov 2026 GSTR-1 return due soon. 5 outward invoices ready to prepare & file.',
      timeAgo: '12m ago',
      category: 'GST Filing',
      isRead: false,
      route: AppRouter.gstr1,
    ),
    DashboardNotificationItem(
      id: 'notif-2',
      title: 'Payment Credited • ₹ 48,500.00',
      message: 'Received against INV-2026-002 from GE T&D India Limited via HDFC NEFT.',
      timeAgo: '1h ago',
      category: 'Payments',
      isRead: false,
      route: AppRouter.invoices,
    ),
    DashboardNotificationItem(
      id: 'notif-3',
      title: 'GSTR-2B Reconciliation Ready',
      message: 'New supplier invoices fetched from GSTN. Match & claim eligible ITC.',
      timeAgo: '3h ago',
      category: 'Compliance',
      isRead: false,
      route: AppRouter.gstr2bReconcile,
    ),
    DashboardNotificationItem(
      id: 'notif-4',
      title: 'TDS Deposit Reminder (ITNS 281)',
      message: 'Pending vendor TDS deduction of ₹ 9,500.00 under Sec 194J.',
      timeAgo: 'Yesterday',
      category: 'TDS Report',
      isRead: true,
      route: AppRouter.tdsReport,
    ),
    DashboardNotificationItem(
      id: 'notif-5',
      title: 'E-Way Bill Compliance',
      message: 'Consignments above ₹ 50,000 require Part B transport & vehicle details.',
      timeAgo: '2d ago',
      category: 'E-Way Bill',
      isRead: true,
      route: AppRouter.ewayBills,
    ),
  ];

  void markAsRead(String id) {
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(isRead: true) else item,
    ];
  }

  void markAllRead() {
    state = [for (final item in state) item.copyWith(isRead: true)];
  }

  void clearAll() {
    state = const [];
  }

  void restoreSample() {
    state = _defaultNotifications;
  }
}

final dashboardNotificationsProvider =
    StateNotifierProvider<DashboardNotificationsNotifier, List<DashboardNotificationItem>>((ref) {
  return DashboardNotificationsNotifier();
});
