import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';

/// Document kind toggle shared across GSTR-2A and GSTR-2B (`Invoice` | `Credit/Debit Note`).
enum GstInwardDocType {
  invoice('Invoice'),
  cdn('Credit/Debit Note');

  final String label;
  const GstInwardDocType(this.label);
}

/// Action state for an IMS inward/outward supply record.
enum ImsActionStatus {
  noAction('No Action', Color(0xFF64748B)),
  accept('Accept', ColorManager.primaryGreen),
  reject('Reject', Color(0xFFDC2626)),
  pending('Pending', Color(0xFFD97706));

  final String label;
  final Color color;
  const ImsActionStatus(this.label, this.color);
}

/// Seven-metric Filter Summary aggregate shown on GSTR-2A, GSTR-2B, and IMS web screens.
class GstFilterSummaryModel {
  final int totalInvoices;
  final double taxableAmount;
  final double totalTax;
  final double totalIgst;
  final double totalSgst;
  final double totalCgst;
  final double totalTransactions;

  const GstFilterSummaryModel({
    required this.totalInvoices,
    required this.taxableAmount,
    required this.totalTax,
    required this.totalIgst,
    required this.totalSgst,
    required this.totalCgst,
    required this.totalTransactions,
  });

  static const empty = GstFilterSummaryModel(
    totalInvoices: 0,
    taxableAmount: 0,
    totalTax: 0,
    totalIgst: 0,
    totalSgst: 0,
    totalCgst: 0,
    totalTransactions: 0,
  );
}

/// Document record representing a supplier invoice or credit/debit note in GSTR-2A / GSTR-2B.
class GstSupplierDocModel {
  final String id;
  final int slNo;
  final String period;
  final GstInwardDocType docType;
  final String supplierGstin;
  final String supplierName;
  final String gstr1FilingStatus;
  final String gstr1FilingDate;
  final String taxpayerType;
  final String invoiceNumber;
  final String invoiceDate;
  final String originalInvoiceNoDate;
  final String itcAvailability;
  final String placeOfSupply;
  final double taxableAmount;
  final double igst;
  final double cgst;
  final double sgst;

  const GstSupplierDocModel({
    required this.id,
    required this.slNo,
    required this.period,
    required this.docType,
    required this.supplierGstin,
    required this.supplierName,
    required this.gstr1FilingStatus,
    required this.gstr1FilingDate,
    required this.taxpayerType,
    required this.invoiceNumber,
    required this.invoiceDate,
    this.originalInvoiceNoDate = '-',
    this.itcAvailability = 'Yes',
    this.placeOfSupply = '05 - Uttarakhand',
    required this.taxableAmount,
    required this.igst,
    required this.cgst,
    required this.sgst,
  });

  double get totalTax => igst + cgst + sgst;
  double get totalAmount => taxableAmount + totalTax;
}

/// Local Purchase Register bill compared against GSTR-2A / GSTR-2B in Step 2 ("My Data (Purchase)").
class GstPurchaseBookDocModel {
  final String id;
  final int slNo;
  final String period;
  final GstInwardDocType docType;
  final String supplierGstin;
  final String supplierName;
  final String billNumber;
  final String billDate;
  final double taxableAmount;
  final double igst;
  final double cgst;
  final double sgst;
  final String reconcileStatus;

  const GstPurchaseBookDocModel({
    required this.id,
    required this.slNo,
    required this.period,
    required this.docType,
    required this.supplierGstin,
    required this.supplierName,
    required this.billNumber,
    required this.billDate,
    required this.taxableAmount,
    required this.igst,
    required this.cgst,
    required this.sgst,
    required this.reconcileStatus,
  });

  double get totalTax => igst + cgst + sgst;
  double get totalAmount => taxableAmount + totalTax;
}

/// IMS (Invoice Management System) document record supporting Inward & Outward workflows.
class ImsInvoiceModel {
  final String id;
  final int slNo;
  final bool isInward;
  final String period;
  final String typeCategory; // All Other ITC, Inward Supplies from ISD, Import of Goods
  final String heading; // B2B - Invoices, etc.
  final String supplierGstin;
  final String supplierName;
  final String invoiceNumber;
  final String invoiceDate;
  final String invoiceType; // Regular, SEZWP, Deemed Export, Credit Note, Debit Note
  final double taxableAmount;
  final double igst;
  final double cgst;
  final double sgst;
  final ImsActionStatus action;

  const ImsInvoiceModel({
    required this.id,
    required this.slNo,
    required this.isInward,
    required this.period,
    required this.typeCategory,
    required this.heading,
    required this.supplierGstin,
    required this.supplierName,
    required this.invoiceNumber,
    required this.invoiceDate,
    required this.invoiceType,
    required this.taxableAmount,
    required this.igst,
    required this.cgst,
    required this.sgst,
    this.action = ImsActionStatus.noAction,
  });

  double get totalTax => igst + cgst + sgst;
  double get totalAmount => taxableAmount + totalTax;

  ImsInvoiceModel copyWith({ImsActionStatus? action}) {
    return ImsInvoiceModel(
      id: id,
      slNo: slNo,
      isInward: isInward,
      period: period,
      typeCategory: typeCategory,
      heading: heading,
      supplierGstin: supplierGstin,
      supplierName: supplierName,
      invoiceNumber: invoiceNumber,
      invoiceDate: invoiceDate,
      invoiceType: invoiceType,
      taxableAmount: taxableAmount,
      igst: igst,
      cgst: cgst,
      sgst: sgst,
      action: action ?? this.action,
    );
  }
}

/// Summary breakdown for GSTR-3B return status & metadata card.
class Gstr3bOverviewModel {
  final String gstin;
  final String legalName;
  final String returnPeriod;
  final String status;
  final String dueDate;
  final double outputLiability;
  final double eligibleItc;
  final double cashPayable;
  final double creditUtilized;
  final double lateFeeInterest;
  final DateTime? lastFetchedAt;

  const Gstr3bOverviewModel({
    required this.gstin,
    required this.legalName,
    required this.returnPeriod,
    required this.status,
    required this.dueDate,
    required this.outputLiability,
    required this.eligibleItc,
    required this.cashPayable,
    required this.creditUtilized,
    required this.lateFeeInterest,
    this.lastFetchedAt,
  });

  Gstr3bOverviewModel copyWith({
    String? gstin,
    String? legalName,
    String? returnPeriod,
    String? status,
    String? dueDate,
    double? outputLiability,
    double? eligibleItc,
    double? cashPayable,
    double? creditUtilized,
    double? lateFeeInterest,
    DateTime? lastFetchedAt,
  }) {
    return Gstr3bOverviewModel(
      gstin: gstin ?? this.gstin,
      legalName: legalName ?? this.legalName,
      returnPeriod: returnPeriod ?? this.returnPeriod,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      outputLiability: outputLiability ?? this.outputLiability,
      eligibleItc: eligibleItc ?? this.eligibleItc,
      cashPayable: cashPayable ?? this.cashPayable,
      creditUtilized: creditUtilized ?? this.creditUtilized,
      lateFeeInterest: lateFeeInterest ?? this.lateFeeInterest,
      lastFetchedAt: lastFetchedAt ?? this.lastFetchedAt,
    );
  }
}
