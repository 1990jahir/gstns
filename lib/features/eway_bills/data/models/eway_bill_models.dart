import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';

/// Data model representing both company-managed E-Way Bills (`Manage Eway Bills`)
/// and third-party E-Way Bills (`Manage Eway Bills By Others`).
class EwayBillModel {
  final int slNo;
  final String status; // Active, Cancelled, Discarded
  final String ewbNo;
  final String ewbDate;
  final String validUptoDate;
  final String documentType; // Sale, Purchase
  final String invoiceNo;
  final String invoiceType; // Tax Invoice, Bill of Supply, Delivery Challan
  final String customerOrVendor;
  final String generatedByGstin;
  final String generatedByCompany;
  final double totalValue;
  final bool isGeneratedByOther;
  final String transporterName;
  final String vehicleNo;
  final int distanceKm;

  const EwayBillModel({
    required this.slNo,
    required this.status,
    required this.ewbNo,
    required this.ewbDate,
    this.validUptoDate = '-',
    this.documentType = 'Sale',
    required this.invoiceNo,
    this.invoiceType = 'Tax Invoice',
    this.customerOrVendor = '',
    this.generatedByGstin = '',
    this.generatedByCompany = '',
    this.totalValue = 0.0,
    this.isGeneratedByOther = false,
    this.transporterName = 'Self / Road Transport',
    this.vehicleNo = 'UK07AB1234',
    this.distanceKm = 45,
  });

  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'active':
        return ColorManager.dashboardGreen;
      case 'cancelled':
        return const Color(0xFFDC2626);
      case 'discarded':
        return const Color(0xFFD97706);
      default:
        return const Color(0xFF64748B);
    }
  }

  EwayBillModel copyWith({
    int? slNo,
    String? status,
    String? validUptoDate,
    String? vehicleNo,
    String? transporterName,
    int? distanceKm,
  }) {
    return EwayBillModel(
      slNo: slNo ?? this.slNo,
      status: status ?? this.status,
      ewbNo: ewbNo,
      ewbDate: ewbDate,
      validUptoDate: validUptoDate ?? this.validUptoDate,
      documentType: documentType,
      invoiceNo: invoiceNo,
      invoiceType: invoiceType,
      customerOrVendor: customerOrVendor,
      generatedByGstin: generatedByGstin,
      generatedByCompany: generatedByCompany,
      totalValue: totalValue,
      isGeneratedByOther: isGeneratedByOther,
      transporterName: transporterName ?? this.transporterName,
      vehicleNo: vehicleNo ?? this.vehicleNo,
      distanceKm: distanceKm ?? this.distanceKm,
    );
  }
}

/// Counts shown in the horizontal carousel status tabs (`All`, `Active`, `Cancelled`, `Discarded`).
class EwayBillCounts {
  final int all;
  final int active;
  final int cancelled;
  final int discarded;

  const EwayBillCounts({
    required this.all,
    required this.active,
    required this.cancelled,
    required this.discarded,
  });

  factory EwayBillCounts.fromList(List<EwayBillModel> list) {
    var active = 0;
    var cancelled = 0;
    var discarded = 0;
    for (final item in list) {
      switch (item.status.toLowerCase()) {
        case 'active':
          active++;
        case 'cancelled':
          cancelled++;
        case 'discarded':
          discarded++;
      }
    }
    return EwayBillCounts(
      all: list.length,
      active: active,
      cancelled: cancelled,
      discarded: discarded,
    );
  }
}
