import 'package:flutter/material.dart';

/// Presentation/data model representing a Tax Invoice matching the GSTSOF web table columns:
/// SL. No, Action, Date, Invoice No., Customer Name, GSTIN, Taxable Amount, Total Tax, Invoice Amount, Status, Due Date
class InvoiceModel {
  final int slNo;
  final String invoiceNo;
  final String date;
  final String customerName;
  final String gstin;
  final String ewbNo;
  final String taxableAmount;
  final String totalTax;
  final String invoiceAmount;
  final String status;
  final String dueDate;
  final Color statusColor;

  const InvoiceModel({
    required this.slNo,
    required this.invoiceNo,
    required this.date,
    required this.customerName,
    required this.gstin,
    this.ewbNo = 'N/A',
    required this.taxableAmount,
    required this.totalTax,
    required this.invoiceAmount,
    required this.status,
    required this.dueDate,
    required this.statusColor,
  });

  InvoiceModel copyWith({
    int? slNo,
    String? status,
    Color? statusColor,
  }) {
    return InvoiceModel(
      slNo: slNo ?? this.slNo,
      invoiceNo: invoiceNo,
      date: date,
      customerName: customerName,
      gstin: gstin,
      ewbNo: ewbNo,
      taxableAmount: taxableAmount,
      totalTax: totalTax,
      invoiceAmount: invoiceAmount,
      status: status ?? this.status,
      dueDate: dueDate,
      statusColor: statusColor ?? this.statusColor,
    );
  }
}

/// Model representing a Credit Note matching the GSTSOF web table columns:
/// SL. No, Action, Date, Credit Note No., Original Invoice No., Customer Name, Reason, Credit Amount, Status
class CreditNoteModel {
  final int slNo;
  final String creditNoteNo;
  final String originalInvoice;
  final String partyName;
  final String date;
  final String reason;
  final String amount;
  final String status;
  final Color statusColor;

  const CreditNoteModel({
    required this.slNo,
    required this.creditNoteNo,
    required this.originalInvoice,
    required this.partyName,
    required this.date,
    required this.reason,
    required this.amount,
    required this.status,
    required this.statusColor,
  });
}

/// Model representing a Delivery Challan matching the GSTSOF web table columns:
/// SL. No, Action, Date, Challan No., Consignee Name, Vehicle No., Goods Type, Approximate Value, Status
class DeliveryChallanModel {
  final int slNo;
  final String challanNo;
  final String receiverName;
  final String date;
  final String vehicleNo;
  final String goodsType;
  final String approxValue;
  final String status;
  final Color statusColor;

  const DeliveryChallanModel({
    required this.slNo,
    required this.challanNo,
    required this.receiverName,
    required this.date,
    required this.vehicleNo,
    required this.goodsType,
    required this.approxValue,
    required this.status,
    required this.statusColor,
  });
}
