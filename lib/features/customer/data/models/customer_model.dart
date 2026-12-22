import '../../../../core/network/models/party_api_models.dart';
import '../../../dashboard/data/models/dashboard_api_models.dart';

/// Model representing a customer matching the GSTSOF web portal table columns
/// and Apidog `PartyListItem` schema.
class CustomerModel {
  final int? id;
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
    this.id,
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

  factory CustomerModel.fromPartyListItem(PartyListItemDto dto, int slNo) {
    final isB2B = (dto.gstin != null && dto.gstin!.trim().isNotEmpty) ||
        (dto.gstTreatment != null && dto.gstTreatment!.id != 4);
    final displayStatus =
        dto.status.toLowerCase() == 'inactive' ? 'Inactive' : 'Active';

    return CustomerModel(
      id: dto.id,
      slNo: slNo,
      customerName: dto.displayName.isNotEmpty ? dto.displayName : dto.name,
      companyName: dto.companyName?.isNotEmpty == true ? dto.companyName! : dto.name,
      gstin: (dto.gstin != null && dto.gstin!.isNotEmpty) ? dto.gstin! : 'URP',
      mobile: dto.mobile ?? '-',
      email: dto.email ?? '-',
      state: dto.state?.name ?? '-',
      type: isB2B ? 'B2B' : 'B2C',
      outstandingBalance: formatDetailedInr(dto.balanceDue),
      status: displayStatus,
    );
  }

  CustomerModel copyWith({int? slNo, String? status}) {
    return CustomerModel(
      id: id,
      slNo: slNo ?? this.slNo,
      customerName: customerName,
      companyName: companyName,
      gstin: gstin,
      mobile: mobile,
      email: email,
      state: state,
      type: type,
      outstandingBalance: outstandingBalance,
      status: status ?? this.status,
    );
  }
}
