/// Strongly-typed Lookup models matching Apidog `/api/v1/lookups/*` schemas.
class LookupStateItem {
  final int id;
  final String name;
  final String code;
  final String shortCode;

  const LookupStateItem({
    required this.id,
    required this.name,
    required this.code,
    required this.shortCode,
  });

  factory LookupStateItem.fromJson(Map<String, dynamic> json) {
    return LookupStateItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      shortCode: json['short_code']?.toString() ?? '',
    );
  }

  static const List<LookupStateItem> defaults = [
    LookupStateItem(id: 5, name: 'Uttarakhand', code: '05', shortCode: 'UK'),
    LookupStateItem(id: 7, name: 'Delhi', code: '07', shortCode: 'DL'),
    LookupStateItem(id: 9, name: 'Uttar Pradesh', code: '09', shortCode: 'UP'),
    LookupStateItem(id: 19, name: 'West Bengal', code: '19', shortCode: 'WB'),
    LookupStateItem(id: 24, name: 'Gujarat', code: '24', shortCode: 'GJ'),
    LookupStateItem(id: 27, name: 'Maharashtra', code: '27', shortCode: 'MH'),
    LookupStateItem(id: 29, name: 'Karnataka', code: '29', shortCode: 'KA'),
    LookupStateItem(id: 33, name: 'Tamil Nadu', code: '33', shortCode: 'TN'),
  ];
}

class LookupUomItem {
  final int id;
  final String shortName;
  final String fullName;

  const LookupUomItem({
    required this.id,
    required this.shortName,
    required this.fullName,
  });

  factory LookupUomItem.fromJson(Map<String, dynamic> json) {
    return LookupUomItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      shortName: json['short_name']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
    );
  }

  static const List<LookupUomItem> defaults = [
    LookupUomItem(id: 1, shortName: 'NOS', fullName: 'Numbers'),
    LookupUomItem(id: 2, shortName: 'PCS', fullName: 'Pieces'),
    LookupUomItem(id: 3, shortName: 'KGS', fullName: 'Kilograms'),
    LookupUomItem(id: 4, shortName: 'BOX', fullName: 'Box'),
    LookupUomItem(id: 5, shortName: 'SET', fullName: 'Sets'),
    LookupUomItem(id: 6, shortName: 'HRS', fullName: 'Hours'),
  ];
}

class LookupGstRateItem {
  final int id;
  final String name;
  final double rate;

  const LookupGstRateItem({
    required this.id,
    required this.name,
    required this.rate,
  });

  factory LookupGstRateItem.fromJson(Map<String, dynamic> json) {
    return LookupGstRateItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      rate: (json['rate'] as num?)?.toDouble() ?? 0.0,
    );
  }

  static const List<LookupGstRateItem> defaults = [
    LookupGstRateItem(id: 1, name: 'GST0', rate: 0),
    LookupGstRateItem(id: 2, name: 'GST5', rate: 5),
    LookupGstRateItem(id: 3, name: 'GST12', rate: 12),
    LookupGstRateItem(id: 4, name: 'GST18', rate: 18),
    LookupGstRateItem(id: 5, name: 'GST28', rate: 28),
  ];
}

class LookupPaymentModeItem {
  final String value;
  final String label;

  const LookupPaymentModeItem({
    required this.value,
    required this.label,
  });

  factory LookupPaymentModeItem.fromJson(Map<String, dynamic> json) {
    return LookupPaymentModeItem(
      value: json['value']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
    );
  }

  static const List<LookupPaymentModeItem> defaults = [
    LookupPaymentModeItem(value: 'CASH', label: 'Cash'),
    LookupPaymentModeItem(value: 'BANK', label: 'Bank Transfer / NEFT / RTGS'),
    LookupPaymentModeItem(value: 'UPI', label: 'UPI'),
    LookupPaymentModeItem(value: 'CHEQUE', label: 'Cheque'),
    LookupPaymentModeItem(value: 'CARD', label: 'Card'),
  ];
}

class LookupTdsSectionItem {
  final int id;
  final String sectionCode;
  final String sectionName;
  final String ledgerName;
  final double rateIndividual;
  final double rateCompany;
  final double thresholdLimit;
  final String applicableTo;

  const LookupTdsSectionItem({
    required this.id,
    required this.sectionCode,
    required this.sectionName,
    required this.ledgerName,
    required this.rateIndividual,
    required this.rateCompany,
    required this.thresholdLimit,
    required this.applicableTo,
  });

  factory LookupTdsSectionItem.fromJson(Map<String, dynamic> json) {
    return LookupTdsSectionItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      sectionCode: json['section_code']?.toString() ?? '',
      sectionName: json['section_name']?.toString() ?? '',
      ledgerName: json['ledger_name']?.toString() ?? '',
      rateIndividual: (json['rate_individual'] as num?)?.toDouble() ?? 0.0,
      rateCompany: (json['rate_company'] as num?)?.toDouble() ?? 0.0,
      thresholdLimit: (json['threshold_limit'] as num?)?.toDouble() ?? 0.0,
      applicableTo: json['applicable_to']?.toString() ?? 'both',
    );
  }

  static const List<LookupTdsSectionItem> defaults = [
    LookupTdsSectionItem(
      id: 1,
      sectionCode: '194C',
      sectionName: 'Contractor Payments',
      ledgerName: 'TDS on Contractors',
      rateIndividual: 1.0,
      rateCompany: 2.0,
      thresholdLimit: 30000,
      applicableTo: 'vendor',
    ),
    LookupTdsSectionItem(
      id: 2,
      sectionCode: '194J',
      sectionName: 'Professional / Technical Fees',
      ledgerName: 'TDS on Professional Fees',
      rateIndividual: 10.0,
      rateCompany: 10.0,
      thresholdLimit: 30000,
      applicableTo: 'both',
    ),
    LookupTdsSectionItem(
      id: 3,
      sectionCode: '194Q',
      sectionName: 'Purchase of Goods',
      ledgerName: 'TDS under Section 194Q',
      rateIndividual: 0.1,
      rateCompany: 0.1,
      thresholdLimit: 5000000,
      applicableTo: 'vendor',
    ),
  ];
}

class LookupCancelReasonItem {
  final String value;
  final int code;
  final String label;

  const LookupCancelReasonItem({
    required this.value,
    required this.code,
    required this.label,
  });

  factory LookupCancelReasonItem.fromJson(Map<String, dynamic> json) {
    return LookupCancelReasonItem(
      value: json['value']?.toString() ?? '',
      code: (json['code'] as num?)?.toInt() ?? 1,
      label: json['label']?.toString() ?? '',
    );
  }

  static const List<LookupCancelReasonItem> defaults = [
    LookupCancelReasonItem(value: 'Duplicate', code: 1, label: 'Duplicate'),
    LookupCancelReasonItem(value: 'DataEntryMistake', code: 2, label: 'Data Entry Mistake'),
    LookupCancelReasonItem(value: 'OrderCancelled', code: 3, label: 'Order Cancelled'),
    LookupCancelReasonItem(value: 'Others', code: 4, label: 'Others'),
  ];
}

class LookupDocumentSeriesItem {
  final int id;
  final String prefix;
  final int nextNumber;
  final String nextNumberPreview;
  final bool isDefault;

  const LookupDocumentSeriesItem({
    required this.id,
    required this.prefix,
    required this.nextNumber,
    required this.nextNumberPreview,
    required this.isDefault,
  });

  factory LookupDocumentSeriesItem.fromJson(Map<String, dynamic> json) {
    return LookupDocumentSeriesItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      prefix: json['prefix']?.toString() ?? '',
      nextNumber: (json['next_number'] as num?)?.toInt() ?? 1,
      nextNumberPreview: json['next_number_preview']?.toString() ?? '',
      isDefault: json['is_default'] == true,
    );
  }
}

class LookupDocumentSeriesResult {
  final List<LookupDocumentSeriesItem> items;
  final int? branchId;

  const LookupDocumentSeriesResult({
    required this.items,
    this.branchId,
  });

  factory LookupDocumentSeriesResult.defaultForType(String docType) {
    final prefix = switch (docType.toLowerCase()) {
      'credit_note' || 'credit-notes' || 'credit-note' => 'CN/2026-27/',
      'debit_note' || 'debit-notes' || 'debit-note' => 'DN/2026-27/',
      'purchase' || 'bills' || 'bill' => 'PUR/2026-27/',
      'delivery_challan' || 'delivery-challan' => 'DC/2026-27/',
      _ => 'INV/2026-27/',
    };
    return LookupDocumentSeriesResult(
      branchId: 0,
      items: [
        LookupDocumentSeriesItem(
          id: 1,
          prefix: prefix,
          nextNumber: 1,
          nextNumberPreview: '${prefix}1',
          isDefault: true,
        ),
      ],
    );
  }
}

class LookupGstTreatmentItem {
  final int id;
  final String name;
  final String description;

  const LookupGstTreatmentItem({
    required this.id,
    required this.name,
    required this.description,
  });

  factory LookupGstTreatmentItem.fromJson(Map<String, dynamic> json) {
    return LookupGstTreatmentItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }

  static const List<LookupGstTreatmentItem> defaults = [
    LookupGstTreatmentItem(
      id: 1,
      name: 'Registered Business - Regular',
      description: 'GST-registered regular taxpayer (GSTIN required)',
    ),
    LookupGstTreatmentItem(
      id: 2,
      name: 'Registered Business - Composition',
      description: 'GST composition dealer (GSTIN required)',
    ),
    LookupGstTreatmentItem(
      id: 3,
      name: 'Unregistered Business',
      description: 'Unregistered B2B business (PAN required)',
    ),
    LookupGstTreatmentItem(
      id: 4,
      name: 'Consumer',
      description: 'End consumer (B2C)',
    ),
    LookupGstTreatmentItem(
      id: 5,
      name: 'Overseas / SEZ',
      description: 'Special Economic Zone or Export party',
    ),
  ];
}
