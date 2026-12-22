/// Model representing a single line item (with optional nested breakdown and drilldown route)
/// used across Trading, Profit & Loss, and Balance Sheet reports.
class ReportLineEntryModel {
  final String label;
  final double amount;
  final bool isCredit;
  final bool isHighlight;
  final String? drilldownRoute;
  final List<ReportLineEntryModel> subItems;

  const ReportLineEntryModel({
    required this.label,
    required this.amount,
    this.isCredit = false,
    this.isHighlight = false,
    this.drilldownRoute,
    this.subItems = const [],
  });
}

/// Complete domain model for the Trading & Profit & Loss statement matching GSTSOF web.
class ProfitLossReportModel {
  final String startDate;
  final String endDate;
  final List<ReportLineEntryModel> tradingDebitItems;
  final double tradingDebitTotal;
  final List<ReportLineEntryModel> tradingCreditItems;
  final double tradingCreditTotal;
  final List<ReportLineEntryModel> plDebitItems;
  final double plDebitTotal;
  final List<ReportLineEntryModel> plCreditItems;
  final double plCreditTotal;
  final double grossProfit;
  final double netProfit;
  final double totalSales;
  final double totalPurchase;

  const ProfitLossReportModel({
    required this.startDate,
    required this.endDate,
    required this.tradingDebitItems,
    required this.tradingDebitTotal,
    required this.tradingCreditItems,
    required this.tradingCreditTotal,
    required this.plDebitItems,
    required this.plDebitTotal,
    required this.plCreditItems,
    required this.plCreditTotal,
    required this.grossProfit,
    required this.netProfit,
    required this.totalSales,
    required this.totalPurchase,
  });
}

/// Nested sub-row inside a Balance Sheet item (e.g., Fixed Assets b/f, Purchase, Depreciation).
class BalanceSheetSubLine {
  final String label;
  final double amount;
  final bool isDeduction;

  const BalanceSheetSubLine({
    required this.label,
    required this.amount,
    this.isDeduction = false,
  });
}

/// Single account row inside a Balance Sheet schedule card.
class BalanceSheetLineItem {
  final String name;
  final double amount;
  final bool isSubtotal;
  final String? drilldownRoute;
  final List<BalanceSheetSubLine> subLines;

  const BalanceSheetLineItem({
    required this.name,
    required this.amount,
    this.isSubtotal = false,
    this.drilldownRoute,
    this.subLines = const [],
  });

  bool get hasNonZeroValue =>
      amount.abs() > 0.001 || subLines.any((s) => s.amount.abs() > 0.001);
}

/// Collapsible schedule group inside Capital & Liabilities or Assets & Properties.
class BalanceSheetSection {
  final String id;
  final String title;
  final double total;
  final String? totalLabel;
  final bool isDeductionSection;
  final List<BalanceSheetLineItem> items;

  const BalanceSheetSection({
    required this.id,
    required this.title,
    required this.total,
    this.totalLabel,
    this.isDeductionSection = false,
    required this.items,
  });

  bool get hasNonZeroActivity =>
      total.abs() > 0.001 || items.any((i) => i.hasNonZeroValue);
}

/// Complete domain model for the Balance Sheet statement matching GSTSOF web.
class BalanceSheetReportModel {
  final String companyName;
  final String startDate;
  final String endDate;
  final double totalLiabilities;
  final double totalAssets;
  final List<BalanceSheetSection> liabilitiesSections;
  final List<BalanceSheetSection> assetsSections;
  final String reconciliationNote;

  const BalanceSheetReportModel({
    required this.companyName,
    required this.startDate,
    required this.endDate,
    required this.totalLiabilities,
    required this.totalAssets,
    required this.liabilitiesSections,
    required this.assetsSections,
    required this.reconciliationNote,
  });

  bool get isBalanced => (totalLiabilities - totalAssets).abs() < 0.01;
}

/// Direction of TDS deduction matching GSTSOF TDS Reports tabs.
enum TdsType { payable, receivable }

/// Single TDS register entry matching all web columns:
/// Date, Voucher No, Branch, Party Name, Invoice No, Section, Base Amount, Rate %, TDS Amount, Status.
class TdsReportEntryModel {
  final int slNo;
  final TdsType type;
  final String date;
  final String voucherNo;
  final String branch;
  final String partyName;
  final String pan;
  final String invoiceNo;
  final String section;
  final double baseAmount;
  final double ratePercent;
  final double tdsAmount;
  final String status;

  const TdsReportEntryModel({
    required this.slNo,
    required this.type,
    required this.date,
    required this.voucherNo,
    required this.branch,
    required this.partyName,
    required this.pan,
    required this.invoiceNo,
    required this.section,
    required this.baseAmount,
    required this.ratePercent,
    required this.tdsAmount,
    required this.status,
  });
}

/// Aggregated TDS summary totals matching the 3 KPI buckets on GSTSOF web.
class TdsReportSummary {
  final double payablePending;
  final double payableDeposited;
  final double receivableAdvanceTax;

  const TdsReportSummary({
    required this.payablePending,
    required this.payableDeposited,
    required this.receivableAdvanceTax,
  });

  double get totalPayable => payablePending + payableDeposited;
}
