import 'package:flutter/material.dart';

/// Represents a row/table in GSTR-1 ("Frequently Used", "Invoice Level", or "Summary Level").
class Gstr1SectionModel {
  final String code;
  final String title;
  final String count;
  final String taxableValue;
  final String totalTax;
  final String totalInvoiceValue;
  final bool isDashValues;
  final String categoryGroup; // 'frequent', 'invoice_level', 'summary_level'

  const Gstr1SectionModel({
    required this.code,
    required this.title,
    required this.count,
    required this.taxableValue,
    required this.totalTax,
    this.totalInvoiceValue = '₹ 0.00',
    this.isDashValues = false,
    this.categoryGroup = 'frequent',
  });

  Gstr1SectionModel copyWith({
    String? count,
    String? taxableValue,
    String? totalTax,
    String? totalInvoiceValue,
    bool? isDashValues,
  }) {
    return Gstr1SectionModel(
      code: code,
      title: title,
      count: count ?? this.count,
      taxableValue: taxableValue ?? this.taxableValue,
      totalTax: totalTax ?? this.totalTax,
      totalInvoiceValue: totalInvoiceValue ?? this.totalInvoiceValue,
      isDashValues: isDashValues ?? this.isDashValues,
      categoryGroup: categoryGroup,
    );
  }
}

/// Invoice entry staged under GSTR-1 Step 2 ("View My Invoices").
class Gstr1InvoiceEntry {
  final String invoiceNo;
  final String date;
  final String customerName;
  final String gstin;
  final String tableType; // B2B, B2C Others, CDNR
  final double taxableAmount;
  final double taxAmount;
  final double totalValue;
  final String uploadStatus; // Ready, Uploaded, Filed

  const Gstr1InvoiceEntry({
    required this.invoiceNo,
    required this.date,
    required this.customerName,
    required this.gstin,
    required this.tableType,
    required this.taxableAmount,
    required this.taxAmount,
    required this.totalValue,
    this.uploadStatus = 'Ready',
  });

  Gstr1InvoiceEntry copyWith({String? uploadStatus}) {
    return Gstr1InvoiceEntry(
      invoiceNo: invoiceNo,
      date: date,
      customerName: customerName,
      gstin: gstin,
      tableType: tableType,
      taxableAmount: taxableAmount,
      taxAmount: taxAmount,
      totalValue: totalValue,
      uploadStatus: uploadStatus ?? this.uploadStatus,
    );
  }
}

class Gstr3bSummarySectionModel {
  final String title;
  final List<Map<String, String>> items;

  const Gstr3bSummarySectionModel({
    required this.title,
    required this.items,
  });
}

class Gstr2bReconcileItemModel {
  final String supplier;
  final String invoiceNo;
  final String date;
  final String booksTax;
  final String portalTax;
  final String status;
  final Color statusColor;
  final String discrepancy;

  const Gstr2bReconcileItemModel({
    required this.supplier,
    required this.invoiceNo,
    required this.date,
    required this.booksTax,
    required this.portalTax,
    required this.status,
    required this.statusColor,
    required this.discrepancy,
  });
}
