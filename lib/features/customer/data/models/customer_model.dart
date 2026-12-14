/// Model representing a customer matching the GSTSOF web portal table columns:
/// SL. No, Action, Customer Name, GSTIN/UIN, Mobile No., Email, City/State, Outstanding Balance, Status
class CustomerModel {
  final int slNo;
  final String customerName;
  final String companyName;
  final String gstin;
  final String mobile;
  final String email;
  final String state;
  final String type; // B2B or B2C
  final String outstandingBalance;
  final String status;

  const CustomerModel({
    required this.slNo,
    required this.customerName,
    required this.companyName,
    required this.gstin,
    required this.mobile,
    required this.email,
    required this.state,
    required this.type,
    required this.outstandingBalance,
    required this.status,
  });
}
