/// Model representing an entry in Trading, Profit & Loss, Balance Sheet, or Party Ledger reports.
class ReportLineEntryModel {
  final String label;
  final String amount;
  final bool isCredit;

  const ReportLineEntryModel({
    required this.label,
    required this.amount,
    this.isCredit = false,
  });
}
