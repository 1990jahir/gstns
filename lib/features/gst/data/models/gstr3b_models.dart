import 'package:flutter/material.dart';

/// Identifiers for the 6 official GSTR-3B return sections shown in the web portal.
enum Gstr3bTableId {
  table31('3.1'),
  table311('3.1.1'),
  table32('3.2'),
  table4('4.'),
  table5('5.'),
  table51('5.1');

  final String code;
  const Gstr3bTableId(this.code);
}

/// Editable detail line item inside each GSTR-3B section's `View Details ->` drawer/sheet.
class Gstr3bTableRowDetail {
  final String natureOfSupply;
  final double taxableValue;
  final double integratedTax;
  final double centralTax;
  final double stateUtTax;
  final double cess;

  const Gstr3bTableRowDetail({
    required this.natureOfSupply,
    this.taxableValue = 0,
    this.integratedTax = 0,
    this.centralTax = 0,
    this.stateUtTax = 0,
    this.cess = 0,
  });

  Gstr3bTableRowDetail copyWith({
    double? taxableValue,
    double? integratedTax,
    double? centralTax,
    double? stateUtTax,
    double? cess,
  }) {
    return Gstr3bTableRowDetail(
      natureOfSupply: natureOfSupply,
      taxableValue: taxableValue ?? this.taxableValue,
      integratedTax: integratedTax ?? this.integratedTax,
      centralTax: centralTax ?? this.centralTax,
      stateUtTax: stateUtTax ?? this.stateUtTax,
      cess: cess ?? this.cess,
    );
  }
}

/// Model representing one of the 6 GSTR-3B summary cards (`3.1`, `3.1.1`, `3.2`, `4.`, `5.`, `5.1`).
class Gstr3bTableCardModel {
  final Gstr3bTableId id;
  final String badgeNumber;
  final String title;
  final IconData icon;
  final List<Gstr3bMetricLine> lines;
  final List<Gstr3bTableRowDetail> details;

  const Gstr3bTableCardModel({
    required this.id,
    required this.badgeNumber,
    required this.title,
    required this.icon,
    required this.lines,
    required this.details,
  });

  double get integratedTaxTotal =>
      details.fold(0.0, (sum, e) => sum + e.integratedTax);
  double get centralTaxTotal =>
      details.fold(0.0, (sum, e) => sum + e.centralTax);
  double get stateUtTaxTotal =>
      details.fold(0.0, (sum, e) => sum + e.stateUtTax);
  double get cessTotal => details.fold(0.0, (sum, e) => sum + e.cess);
  double get taxableTotal =>
      details.fold(0.0, (sum, e) => sum + e.taxableValue);

  double get totalTaxSum =>
      integratedTaxTotal + centralTaxTotal + stateUtTaxTotal + cessTotal;

  Gstr3bTableCardModel copyWith({
    List<Gstr3bMetricLine>? lines,
    List<Gstr3bTableRowDetail>? details,
  }) {
    return Gstr3bTableCardModel(
      id: id,
      badgeNumber: badgeNumber,
      title: title,
      icon: icon,
      lines: lines ?? this.lines,
      details: details ?? this.details,
    );
  }
}

class Gstr3bMetricLine {
  final String label;
  final double amount;

  const Gstr3bMetricLine({required this.label, required this.amount});
}

/// Complete domain/data aggregate for a GSTR-3B return period.
class Gstr3bReturnModel {
  final String gstin;
  final String legalName;
  final String returnPeriod;
  final String status; // Pending, Saved, Filed
  final String dueDate;
  final bool hasSystemGeneratedSummary;
  final DateTime? lastFetchedAt;
  final DateTime? lastSavedAt;
  final List<Gstr3bTableCardModel> tables;

  const Gstr3bReturnModel({
    required this.gstin,
    required this.legalName,
    required this.returnPeriod,
    required this.status,
    required this.dueDate,
    this.hasSystemGeneratedSummary = false,
    this.lastFetchedAt,
    this.lastSavedAt,
    required this.tables,
  });

  double get outputLiability {
    final t31 = tables.firstWhere((e) => e.id == Gstr3bTableId.table31);
    final t311 = tables.firstWhere((e) => e.id == Gstr3bTableId.table311);
    return t31.totalTaxSum + t311.totalTaxSum;
  }

  double get eligibleItc {
    final t4 = tables.firstWhere((e) => e.id == Gstr3bTableId.table4);
    return t4.totalTaxSum;
  }

  double get interestLateFee {
    final t51 = tables.firstWhere((e) => e.id == Gstr3bTableId.table51);
    return t51.totalTaxSum;
  }

  double get netTaxPayableInCash {
    final diff = (outputLiability - eligibleItc).clamp(0.0, double.infinity);
    return diff + interestLateFee;
  }

  Gstr3bReturnModel copyWith({
    String? gstin,
    String? legalName,
    String? returnPeriod,
    String? status,
    String? dueDate,
    bool? hasSystemGeneratedSummary,
    DateTime? lastFetchedAt,
    DateTime? lastSavedAt,
    List<Gstr3bTableCardModel>? tables,
  }) {
    return Gstr3bReturnModel(
      gstin: gstin ?? this.gstin,
      legalName: legalName ?? this.legalName,
      returnPeriod: returnPeriod ?? this.returnPeriod,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      hasSystemGeneratedSummary:
          hasSystemGeneratedSummary ?? this.hasSystemGeneratedSummary,
      lastFetchedAt: lastFetchedAt ?? this.lastFetchedAt,
      lastSavedAt: lastSavedAt ?? this.lastSavedAt,
      tables: tables ?? this.tables,
    );
  }
}
