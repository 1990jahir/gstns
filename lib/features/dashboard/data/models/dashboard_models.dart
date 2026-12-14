/// Data model for Income vs Expense metrics
class IncomeExpenseModel {
  final String period;
  final String profitMargin;
  final String totalIncome;
  final String totalExpense;
  final double incomeRatio;
  final double expenseRatio;

  const IncomeExpenseModel({
    required this.period,
    required this.profitMargin,
    required this.totalIncome,
    required this.totalExpense,
    required this.incomeRatio,
    required this.expenseRatio,
  });
}

/// Data model for Overview 4-metric cards
class OverviewMetricItem {
  final String title;
  final String amount;
  final String count;
  final String trend;
  final bool isPositive;
  final List<double> sparklinePoints;

  const OverviewMetricItem({
    required this.title,
    required this.amount,
    required this.count,
    required this.trend,
    required this.isPositive,
    required this.sparklinePoints,
  });
}

/// Data model for Flow Chart Detail Box
class FlowDetailModel {
  final String periodLabel;
  final String profitBadge;
  final String saleAmount;
  final String purchaseAmount;
  final String creditNoteAmount;
  final String grossProfitAmount;

  const FlowDetailModel({
    required this.periodLabel,
    required this.profitBadge,
    required this.saleAmount,
    required this.purchaseAmount,
    required this.creditNoteAmount,
    required this.grossProfitAmount,
  });
}
