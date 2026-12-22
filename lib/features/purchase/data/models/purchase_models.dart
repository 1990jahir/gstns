import 'package:flutter/material.dart';
import '../../../../core/network/models/party_api_models.dart';
import '../../../dashboard/data/models/dashboard_api_models.dart';

/// Model representing a Vendor matching the GSTSOF web table columns and Apidog `PartyListItem`:
/// SL. No, Action, Vendor Name, GSTIN, Phone/Mobile, Email, State, Payable Balance, Status
class VendorModel {
  final int? id;
  final int slNo;
  final String vendorName;
  final String tradeName;
  final String gstin;
  final String pan;
  final String phone;
  final String email;
  final String state;
  final String totalPayable;
  final String status;

  const VendorModel({
    this.id,
    required this.slNo,
    required this.vendorName,
    required this.tradeName,
    required this.gstin,
    required this.pan,
    required this.phone,
    required this.email,
    required this.state,
    required this.totalPayable,
    required this.status,
  });

  factory VendorModel.fromPartyListItem(PartyListItemDto dto, int slNo) {
    final displayStatus =
        dto.status.toLowerCase() == 'inactive' ? 'Inactive' : 'Active';
    return VendorModel(
      id: dto.id,
      slNo: slNo,
      vendorName: dto.displayName.isNotEmpty ? dto.displayName : dto.name,
      tradeName: dto.companyName?.isNotEmpty == true ? dto.companyName! : dto.name,
      gstin: (dto.gstin != null && dto.gstin!.isNotEmpty) ? dto.gstin! : 'URP',
      pan: dto.pan ?? '-',
      phone: dto.mobile ?? '-',
      email: dto.email ?? '-',
      state: dto.state?.name ?? '-',
      totalPayable: formatDetailedInr(dto.balanceDue),
      status: displayStatus,
    );
  }

  VendorModel copyWith({int? slNo, String? status}) {
    return VendorModel(
      id: id,
      slNo: slNo ?? this.slNo,
      vendorName: vendorName,
      tradeName: tradeName,
      gstin: gstin,
      pan: pan,
      phone: phone,
      email: email,
      state: state,
      totalPayable: totalPayable,
      status: status ?? this.status,
    );
  }
}

/// Model representing a Purchase Bill matching the GSTSOF web table columns:
/// SL. No, Action, Date, Bill No., Vendor Name, GSTIN, Taxable Value, Total Tax, Total Amount, ITC Status, Due Date
class PurchaseBillModel {
  final int slNo;
  final String billNo;
  final String vendor;
  final String gstin;
  final String date;
  final String ewbNo;
  final String taxableValue;
  final String totalTax;
  final String amount;
  final String itcStatus;
  final Color itcColor;
  final String status;
  final String dueDate;

  const PurchaseBillModel({
    required this.slNo,
    required this.billNo,
    required this.vendor,
    required this.gstin,
    required this.date,
    this.ewbNo = 'N/A',
    required this.taxableValue,
    required this.totalTax,
    required this.amount,
    required this.itcStatus,
    required this.itcColor,
    required this.status,
    required this.dueDate,
  });

  PurchaseBillModel copyWith({
    int? slNo,
    String? status,
  }) {
    return PurchaseBillModel(
      slNo: slNo ?? this.slNo,
      billNo: billNo,
      vendor: vendor,
      gstin: gstin,
      date: date,
      ewbNo: ewbNo,
      taxableValue: taxableValue,
      totalTax: totalTax,
      amount: amount,
      itcStatus: itcStatus,
      itcColor: itcColor,
      status: status ?? this.status,
      dueDate: dueDate,
    );
  }
}

class IncomingInvoiceModel {
  final String supplier;
  final String gstin;
  final String invoiceNo;
  final String invoiceDate;
  final String amount;
  final String itcAvailable;
  final String syncStatus;
  final Color syncColor;

  const IncomingInvoiceModel({
    required this.supplier,
    required this.gstin,
    required this.invoiceNo,
    required this.invoiceDate,
    required this.amount,
    required this.itcAvailable,
    required this.syncStatus,
    required this.syncColor,
  });
}

/// Model representing a Debit Note matching every column of gstsof.com/user/debit-notes/list:
/// Sl No, Status, Invoice No., Invoice Date, Invoice Amount, Debit Note Date, Debit Note No.,
/// EWB No., Company Name, Vendor GSTIN, Taxable Amount, Debit Amount, Reason
class DebitNoteModel {
  final int slNo;
  final String debitNoteNo;
  final String vendor; // Company Name
  final String vendorGstin;
  final String billRef; // Invoice No.
  final String invoiceDate;
  final String invoiceAmount;
  final String date; // Debit Note Date
  final String ewbNo;
  final String taxableAmount;
  final String reason;
  final String amount;
  final String status; // Active | Cancelled | Deleted
  final Color statusColor;

  const DebitNoteModel({
    required this.slNo,
    required this.debitNoteNo,
    required this.vendor,
    this.vendorGstin = 'URP',
    required this.billRef,
    this.invoiceDate = '',
    this.invoiceAmount = '0.00',
    required this.date,
    this.ewbNo = 'N/A',
    this.taxableAmount = '0.00',
    required this.reason,
    required this.amount,
    required this.status,
    required this.statusColor,
  });

  DebitNoteModel copyWith({
    int? slNo,
    String? debitNoteNo,
    String? vendor,
    String? vendorGstin,
    String? billRef,
    String? invoiceDate,
    String? invoiceAmount,
    String? date,
    String? ewbNo,
    String? taxableAmount,
    String? reason,
    String? amount,
    String? status,
    Color? statusColor,
  }) {
    return DebitNoteModel(
      slNo: slNo ?? this.slNo,
      debitNoteNo: debitNoteNo ?? this.debitNoteNo,
      vendor: vendor ?? this.vendor,
      vendorGstin: vendorGstin ?? this.vendorGstin,
      billRef: billRef ?? this.billRef,
      invoiceDate: invoiceDate ?? this.invoiceDate,
      invoiceAmount: invoiceAmount ?? this.invoiceAmount,
      date: date ?? this.date,
      ewbNo: ewbNo ?? this.ewbNo,
      taxableAmount: taxableAmount ?? this.taxableAmount,
      reason: reason ?? this.reason,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      statusColor: statusColor ?? this.statusColor,
    );
  }
}
