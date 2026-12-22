import 'dashboard_models.dart';

/// Strongly-typed API DTOs matching Apidog Dashboard schemas:
/// - `GET /api/v1/dashboard/overview`
/// - `GET /api/v1/dashboard/chart`
/// - `GET /api/v1/dashboard/income-expense`
/// - `GET /api/v1/dashboard/recent-activity`

String formatCompactInr(double amount) {
  final abs = amount.abs();
  final sign = amount < 0 ? '-' : '';
  if (abs >= 10000000) {
    return '$sign₹${(abs / 10000000).toStringAsFixed(2)} Cr';
  }
  if (abs >= 100000) {
    return '$sign₹${(abs / 100000).toStringAsFixed(2)} L';
  }
  return '$sign₹ ${abs.toStringAsFixed(2)}';
}

String formatDetailedInr(double amount) {
  final fixed = amount.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final intPart = parts[0];
  final decPart = parts[1];
  String formatted;
  if (intPart.length <= 3) {
    formatted = intPart;
  } else {
    final last3 = intPart.substring(intPart.length - 3);
    final rest = intPart.substring(0, intPart.length - 3);
    final buf = StringBuffer();
    for (var i = 0; i < rest.length; i++) {
      final posFromRight = rest.length - i;
      buf.write(rest[i]);
      if (posFromRight > 1 && posFromRight % 2 == 1) {
        buf.write(',');
      }
    }
    formatted = '$buf,$last3';
  }
  return '${amount < 0 ? '-' : ''}₹ $formatted.$decPart';
}

class DashboardCardDto {
  final double amount;
  final int count;
  final double growth;
  final String trend; // "positive" | "negative"

  const DashboardCardDto({
    required this.amount,
    required this.count,
    required this.growth,
    required this.trend,
  });

  factory DashboardCardDto.fromJson(Map<String, dynamic> json) {
    return DashboardCardDto(
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      count: (json['count'] as num?)?.toInt() ?? 0,
      growth: (json['growth'] as num?)?.toDouble() ?? 0.0,
      trend: json['trend']?.toString() ?? 'positive',
    );
  }

  OverviewMetricItem toOverviewMetric({
    required String title,
    required String countLabel,
    required String comparisonLabel,
    required List<double> sparklinePoints,
  }) {
    final isPos = trend.toLowerCase() != 'negative';
    return OverviewMetricItem(
      title: title,
      amount: formatCompactInr(amount),
      count: '$count $countLabel',
      trend: '${growth.toStringAsFixed(1)}% $comparisonLabel',
      isPositive: isPos,
      sparklinePoints: sparklinePoints,
    );
  }
}

class DashboardOverviewDto {
  final DashboardCardDto invoice;
  final DashboardCardDto purchase;
  final DashboardCardDto creditNote;
  final DashboardCardDto ewaybill;
  final String periodFrom;
  final String periodTo;

  const DashboardOverviewDto({
    required this.invoice,
    required this.purchase,
    required this.creditNote,
    required this.ewaybill,
    this.periodFrom = '',
    this.periodTo = '',
  });

  factory DashboardOverviewDto.fromJson(Map<String, dynamic> json) {
    final period = (json['period'] as Map?)?.cast<String, dynamic>() ?? const {};
    return DashboardOverviewDto(
      invoice: DashboardCardDto.fromJson(
        (json['invoice'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      purchase: DashboardCardDto.fromJson(
        (json['purchase'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      creditNote: DashboardCardDto.fromJson(
        (json['credit_note'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      ewaybill: DashboardCardDto.fromJson(
        (json['ewaybill'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      periodFrom: period['from']?.toString() ?? '',
      periodTo: period['to']?.toString() ?? '',
    );
  }

  Map<String, OverviewMetricItem> toMetricsMap() => {
        'tax': invoice.toOverviewMetric(
          title: 'Tax Invoices',
          countLabel: 'Invoices',
          comparisonLabel: 'vs prev period',
          sparklinePoints: const [0.2, 0.4, 0.35, 0.7, 0.6, 0.85, 0.8],
        ),
        'eway': ewaybill.toOverviewMetric(
          title: 'E-Way Bills',
          countLabel: 'Bills',
          comparisonLabel: 'vs prev period',
          sparklinePoints: const [0.15, 0.3, 0.5, 0.4, 0.65, 0.6, 0.75],
        ),
        'purchase': purchase.toOverviewMetric(
          title: 'Purchase\nInvoices',
          countLabel: 'Invoices',
          comparisonLabel: 'vs prev period',
          sparklinePoints: const [0.5, 0.3, 0.45, 0.25, 0.4, 0.3, 0.2],
        ),
        'credit': creditNote.toOverviewMetric(
          title: 'Credit Notes',
          countLabel: 'Notes',
          comparisonLabel: 'vs prev period',
          sparklinePoints: const [0.2, 0.35, 0.3, 0.6, 0.5, 0.8, 0.75],
        ),
      };
}

class DashboardGrossProfitLossItem {
  final double value;
  final double percentage;
  final String type; // "profit" | "loss"

  const DashboardGrossProfitLossItem({
    required this.value,
    required this.percentage,
    required this.type,
  });

  factory DashboardGrossProfitLossItem.fromJson(Map<String, dynamic> json) {
    return DashboardGrossProfitLossItem(
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
      type: json['type']?.toString() ?? 'profit',
    );
  }
}

class DashboardChartDto {
  final String range;
  final List<String> labels;
  final List<double> sale;
  final List<double> purchase;
  final List<double> cn;
  final List<double> dn;
  final List<double> payment;
  final List<double> receipt;
  final List<double> openingStock;
  final List<double> closingStock;
  final List<DashboardGrossProfitLossItem> grossProfitLoss;

  const DashboardChartDto({
    required this.range,
    required this.labels,
    required this.sale,
    required this.purchase,
    required this.cn,
    this.dn = const [],
    this.payment = const [],
    this.receipt = const [],
    this.openingStock = const [],
    this.closingStock = const [],
    required this.grossProfitLoss,
  });

  factory DashboardChartDto.fromJson(Map<String, dynamic> json) {
    List<double> numList(String key) => ((json[key] as List?) ?? const [])
        .map((e) => (e as num?)?.toDouble() ?? 0.0)
        .toList();

    return DashboardChartDto(
      range: json['range']?.toString() ?? '12M',
      labels: ((json['labels'] as List?) ?? const []).map((e) => e.toString()).toList(),
      sale: numList('sale'),
      purchase: numList('purchase'),
      cn: numList('cn'),
      dn: numList('dn'),
      payment: numList('payment'),
      receipt: numList('receipt'),
      openingStock: numList('opening_stock'),
      closingStock: numList('closing_stock'),
      grossProfitLoss: ((json['gross_profit_loss'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => DashboardGrossProfitLossItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  /// Normalizes series values to [0.05..0.95] range so the chart canvas renders cleanly.
  ({
    List<String> months,
    List<double> salePoints,
    List<double> purchasePoints,
    List<double> creditPoints,
    FlowDetailModel detail,
  }) toPresentationData() {
    var maxVal = 1.0;
    for (final v in [...sale, ...purchase, ...cn]) {
      if (v > maxVal) maxVal = v;
    }

    List<double> norm(List<double> source) => source
        .map((v) => ((v / maxVal).clamp(0.04, 0.95)).toDouble())
        .toList();

    // Pick the latest period with activity (future months in FY return 0) so the card highlights active data.
    var activeIdx = labels.isNotEmpty ? labels.length - 1 : 0;
    for (var i = labels.length - 1; i >= 0; i--) {
      final sVal = i < sale.length ? sale[i] : 0.0;
      final pVal = i < purchase.length ? purchase[i] : 0.0;
      final cVal = i < cn.length ? cn[i] : 0.0;
      if (sVal != 0 || pVal != 0 || cVal != 0) {
        activeIdx = i;
        break;
      }
    }

    final activeLabel = labels.isNotEmpty ? labels[activeIdx] : range;
    final activeSale = activeIdx < sale.length ? sale[activeIdx] : 0.0;
    final activePurchase = activeIdx < purchase.length ? purchase[activeIdx] : 0.0;
    final activeCn = activeIdx < cn.length ? cn[activeIdx] : 0.0;
    final activeGp = activeIdx < grossProfitLoss.length
        ? grossProfitLoss[activeIdx]
        : (grossProfitLoss.isNotEmpty
            ? grossProfitLoss.last
            : DashboardGrossProfitLossItem(
                value: activeSale - activePurchase,
                percentage: activeSale > 0
                    ? ((activeSale - activePurchase) / activeSale) * 100
                    : 0,
                type: (activeSale - activePurchase) >= 0 ? 'profit' : 'loss',
              ));

    final badgePrefix = activeGp.type.toLowerCase() == 'loss' ? 'Loss' : 'Profit';
    return (
      months: labels.isEmpty ? const ['No Data'] : labels,
      salePoints: sale.isEmpty ? const [0.1] : norm(sale),
      purchasePoints: purchase.isEmpty ? const [0.1] : norm(purchase),
      creditPoints: cn.isEmpty ? const [0.05] : norm(cn),
      detail: FlowDetailModel(
        periodLabel: activeLabel,
        profitBadge: '$badgePrefix ${activeGp.percentage.abs().toStringAsFixed(2)}%',
        saleAmount: formatDetailedInr(activeSale),
        purchaseAmount: formatDetailedInr(activePurchase),
        creditNoteAmount: formatDetailedInr(activeCn),
        grossProfitAmount: formatDetailedInr(activeGp.value),
      ),
    );
  }
}

class DashboardIncomeExpenseDto {
  final double income;
  final double expense;
  final double profitMargin;
  final String periodName;
  final String from;
  final String to;

  const DashboardIncomeExpenseDto({
    required this.income,
    required this.expense,
    required this.profitMargin,
    required this.periodName,
    this.from = '',
    this.to = '',
  });

  factory DashboardIncomeExpenseDto.fromJson(Map<String, dynamic> json) {
    final period = (json['period'] as Map?)?.cast<String, dynamic>() ?? const {};
    return DashboardIncomeExpenseDto(
      income: (json['income'] as num?)?.toDouble() ?? 0.0,
      expense: (json['expense'] as num?)?.toDouble() ?? 0.0,
      profitMargin: (json['profit_margin'] as num?)?.toDouble() ?? 0.0,
      periodName: period['name']?.toString() ?? 'This Month',
      from: period['from']?.toString() ?? '',
      to: period['to']?.toString() ?? '',
    );
  }

  IncomeExpenseModel toIncomeExpenseModel(String selectedLabel) {
    final maxVal = income > expense ? (income == 0 ? 1.0 : income) : (expense == 0 ? 1.0 : expense);
    return IncomeExpenseModel(
      period: selectedLabel,
      profitMargin: '${profitMargin.toStringAsFixed(2)}%',
      totalIncome: formatDetailedInr(income),
      totalExpense: formatDetailedInr(expense),
      incomeRatio: (income / maxVal).clamp(0.0, 1.0),
      expenseRatio: (expense / maxVal).clamp(0.0, 1.0),
    );
  }
}

class RecentActivityItemDto {
  final int id;
  final String section;
  final String description;
  final String type;
  final String? module;
  final int? recordId;
  final String? at;
  final String timeAgo;

  const RecentActivityItemDto({
    required this.id,
    required this.section,
    required this.description,
    required this.type,
    this.module,
    this.recordId,
    this.at,
    required this.timeAgo,
  });

  factory RecentActivityItemDto.fromJson(Map<String, dynamic> json) {
    return RecentActivityItemDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      section: json['section']?.toString() ?? 'RECENT',
      description: json['description']?.toString() ?? '',
      type: json['type']?.toString() ?? 'Activity',
      module: json['module']?.toString(),
      recordId: (json['record_id'] as num?)?.toInt(),
      at: json['at']?.toString(),
      timeAgo: json['time_ago']?.toString() ?? '',
    );
  }
}
