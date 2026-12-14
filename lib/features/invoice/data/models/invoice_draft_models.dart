import 'package:flutter/material.dart';

/// Seller's default registered GST state (matching GSTSOF demo profile in Kolkata, West Bengal).
const String kSellerGstState = 'West Bengal (19)';

/// Official Indian GST State / UT codes used in Place of Supply & GSTIN lookup.
const List<String> kIndianGstStates = [
  'West Bengal (19)',
  'Andhra Pradesh (37)',
  'Assam (18)',
  'Bihar (10)',
  'Chhattisgarh (22)',
  'Delhi (07)',
  'Goa (30)',
  'Gujarat (24)',
  'Haryana (06)',
  'Himachal Pradesh (02)',
  'Jharkhand (20)',
  'Karnataka (29)',
  'Kerala (32)',
  'Madhya Pradesh (23)',
  'Maharashtra (27)',
  'Odisha (21)',
  'Punjab (03)',
  'Rajasthan (08)',
  'Tamil Nadu (33)',
  'Telangana (36)',
  'Uttar Pradesh (09)',
  'Uttarakhand (05)',
];

enum InvoiceDiscountType { percent, amount }

enum InvoiceTaxType { excludeTax, includeTax }

extension InvoiceTaxTypeX on InvoiceTaxType {
  String get label => this == InvoiceTaxType.excludeTax ? 'Exclude Tax' : 'Include Tax';

  static InvoiceTaxType fromLabel(String value) =>
      value == 'Include Tax' ? InvoiceTaxType.includeTax : InvoiceTaxType.excludeTax;
}

/// Maps 2-digit GSTIN state code prefix to full Place of Supply label.
String? stateFromGstin(String gstin) {
  final cleaned = gstin.trim();
  if (cleaned.length < 2) return null;
  final prefix = '(${cleaned.substring(0, 2)})';
  for (final state in kIndianGstStates) {
    if (state.endsWith(prefix)) return state;
  }
  return null;
}

/// Formats a numeric value using Indian numbering system (e.g., ₹ 1,22,881.35).
String formatInr(double value, {bool includeSymbol = true}) {
  final isNegative = value < 0;
  final fixed = value.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final intPart = parts[0];
  final decPart = parts[1];

  String formattedInt;
  if (intPart.length <= 3) {
    formattedInt = intPart;
  } else {
    final lastThree = intPart.substring(intPart.length - 3);
    final remaining = intPart.substring(0, intPart.length - 3);
    final buffer = StringBuffer();
    for (int i = 0; i < remaining.length; i++) {
      final posFromRight = remaining.length - i;
      buffer.write(remaining[i]);
      if (posFromRight > 1 && posFromRight % 2 == 1) {
        buffer.write(',');
      }
    }
    formattedInt = '$buffer,$lastThree';
  }

  final sign = isNegative ? '-' : '';
  final symbol = includeSymbol ? '₹ ' : '';
  return '$sign$symbol$formattedInt.$decPart';
}

/// Single line item in the Create Invoice table matching web fields:
/// Item Details, HSN, Stock in Hand, Quantity, Rate, Discount (Type %/₹ & Amount), Tax (% & Amount), CESS, Taxable Amount.
@immutable
class InvoiceLineItem {
  final String id;
  final String name;
  final String hsn;
  final String stockInHand;
  final double quantity;
  final String unit;
  final double rate;
  final InvoiceDiscountType discountType;
  final double discountValue;
  final double taxRatePercent;
  final double cessPercent;

  const InvoiceLineItem({
    required this.id,
    required this.name,
    required this.hsn,
    this.stockInHand = '',
    required this.quantity,
    required this.unit,
    required this.rate,
    this.discountType = InvoiceDiscountType.percent,
    this.discountValue = 0.0,
    this.taxRatePercent = 18.0,
    this.cessPercent = 0.0,
  });

  double get grossAmount => quantity * rate;

  double get discountAmount {
    if (discountType == InvoiceDiscountType.percent) {
      return grossAmount * (discountValue.clamp(0.0, 100.0) / 100.0);
    }
    return discountValue.clamp(0.0, grossAmount);
  }

  double get netAmountAfterDiscount => (grossAmount - discountAmount).clamp(0.0, double.infinity);

  double taxableAmountFor({required InvoiceTaxType taxType, required bool isBillOfSupply}) {
    if (isBillOfSupply || taxType == InvoiceTaxType.excludeTax) {
      return netAmountAfterDiscount;
    }
    final combinedRate = (taxRatePercent + cessPercent) / 100.0;
    if (combinedRate <= 0) return netAmountAfterDiscount;
    return netAmountAfterDiscount / (1.0 + combinedRate);
  }

  double taxAmountFor({required InvoiceTaxType taxType, required bool isBillOfSupply}) {
    if (isBillOfSupply) return 0.0;
    return taxableAmountFor(taxType: taxType, isBillOfSupply: false) * (taxRatePercent / 100.0);
  }

  double cessAmountFor({required InvoiceTaxType taxType, required bool isBillOfSupply}) {
    if (isBillOfSupply) return 0.0;
    return taxableAmountFor(taxType: taxType, isBillOfSupply: false) * (cessPercent / 100.0);
  }

  double lineTotalFor({required InvoiceTaxType taxType, required bool isBillOfSupply}) {
    if (isBillOfSupply) return netAmountAfterDiscount;
    if (taxType == InvoiceTaxType.includeTax) return netAmountAfterDiscount;
    return netAmountAfterDiscount +
        taxAmountFor(taxType: taxType, isBillOfSupply: false) +
        cessAmountFor(taxType: taxType, isBillOfSupply: false);
  }

  // Convenience getters defaulting to Exclude Tax
  double get taxableAmount => taxableAmountFor(taxType: InvoiceTaxType.excludeTax, isBillOfSupply: false);
  double get taxAmount => taxAmountFor(taxType: InvoiceTaxType.excludeTax, isBillOfSupply: false);
  double get cessAmount => cessAmountFor(taxType: InvoiceTaxType.excludeTax, isBillOfSupply: false);
  double get lineTotal => lineTotalFor(taxType: InvoiceTaxType.excludeTax, isBillOfSupply: false);

  Map<String, dynamic> toJson({
    InvoiceTaxType taxType = InvoiceTaxType.excludeTax,
    bool isBillOfSupply = false,
  }) =>
      {
        'id': id,
        'name': name,
        'hsn': hsn,
        'stock_in_hand': stockInHand,
        'quantity': quantity,
        'unit': unit,
        'rate': rate,
        'discount_type': discountType == InvoiceDiscountType.percent ? '%' : '₹',
        'discount_value': discountValue,
        'discount_amount': discountAmount,
        'tax_rate_percent': taxRatePercent,
        'cess_percent': cessPercent,
        'taxable_amount': taxableAmountFor(taxType: taxType, isBillOfSupply: isBillOfSupply),
        'tax_amount': taxAmountFor(taxType: taxType, isBillOfSupply: isBillOfSupply),
        'cess_amount': cessAmountFor(taxType: taxType, isBillOfSupply: isBillOfSupply),
        'line_total': lineTotalFor(taxType: taxType, isBillOfSupply: isBillOfSupply),
      };

  InvoiceLineItem copyWith({
    String? id,
    String? name,
    String? hsn,
    String? stockInHand,
    double? quantity,
    String? unit,
    double? rate,
    InvoiceDiscountType? discountType,
    double? discountValue,
    double? taxRatePercent,
    double? cessPercent,
  }) {
    return InvoiceLineItem(
      id: id ?? this.id,
      name: name ?? this.name,
      hsn: hsn ?? this.hsn,
      stockInHand: stockInHand ?? this.stockInHand,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      rate: rate ?? this.rate,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
      taxRatePercent: taxRatePercent ?? this.taxRatePercent,
      cessPercent: cessPercent ?? this.cessPercent,
    );
  }
}

/// Live computed GST invoice summary mirroring the web Invoice Summary & table footer totals.
@immutable
class InvoiceDraftTotals {
  final double totalQuantity;
  final double subtotal;
  final double itemDiscount;
  final double extraDiscount;
  final double taxableAmount;
  final double cgstAmount;
  final double sgstAmount;
  final double igstAmount;
  final double cessAmount;
  final double shippingCharges;
  final double packagingCharges;
  final double tcsAmount;
  final double roundOffAmount;
  final double grandTotal;
  final bool isInterState;

  const InvoiceDraftTotals({
    required this.totalQuantity,
    required this.subtotal,
    required this.itemDiscount,
    required this.extraDiscount,
    required this.taxableAmount,
    required this.cgstAmount,
    required this.sgstAmount,
    required this.igstAmount,
    required this.cessAmount,
    required this.shippingCharges,
    required this.packagingCharges,
    required this.tcsAmount,
    required this.roundOffAmount,
    required this.grandTotal,
    required this.isInterState,
  });

  double get totalTax => cgstAmount + sgstAmount + igstAmount;
  double get totalTaxAndCess => totalTax + cessAmount;
  double get totalDiscount => itemDiscount + extraDiscount;

  factory InvoiceDraftTotals.compute({
    required List<InvoiceLineItem> items,
    required String placeOfSupply,
    required bool isBillOfSupply,
    InvoiceTaxType taxType = InvoiceTaxType.excludeTax,
    double extraDiscount = 0.0,
    double shippingCharges = 0.0,
    double packagingCharges = 0.0,
    double tcsAmount = 0.0,
    bool autoRoundOff = false,
  }) {
    final isInterState = placeOfSupply.trim() != kSellerGstState;

    double totalQty = 0;
    double subtotal = 0;
    double itemDiscount = 0;
    double itemsTaxable = 0;
    double totalGst = 0;
    double totalCess = 0;

    for (final item in items) {
      totalQty += item.quantity;
      subtotal += item.grossAmount;
      itemDiscount += item.discountAmount;
      itemsTaxable += item.taxableAmountFor(taxType: taxType, isBillOfSupply: isBillOfSupply);
      totalGst += item.taxAmountFor(taxType: taxType, isBillOfSupply: isBillOfSupply);
      totalCess += item.cessAmountFor(taxType: taxType, isBillOfSupply: isBillOfSupply);
    }

    final appliedExtraDiscount = extraDiscount.clamp(0.0, itemsTaxable);
    final taxableAfterDiscount = (itemsTaxable - appliedExtraDiscount).clamp(0.0, double.infinity);

    final taxScale = itemsTaxable > 0 ? (taxableAfterDiscount / itemsTaxable) : 1.0;
    final adjustedGst = totalGst * taxScale;
    final adjustedCess = totalCess * taxScale;

    final cgst = isInterState ? 0.0 : adjustedGst / 2.0;
    final sgst = isInterState ? 0.0 : adjustedGst / 2.0;
    final igst = isInterState ? adjustedGst : 0.0;

    final preRoundTotal =
        taxableAfterDiscount + cgst + sgst + igst + adjustedCess + shippingCharges + packagingCharges + tcsAmount;

    final roundedTotal = autoRoundOff ? preRoundTotal.roundToDouble() : preRoundTotal;
    final roundOff = autoRoundOff ? (roundedTotal - preRoundTotal) : 0.0;

    return InvoiceDraftTotals(
      totalQuantity: totalQty,
      subtotal: subtotal,
      itemDiscount: itemDiscount,
      extraDiscount: appliedExtraDiscount,
      taxableAmount: taxableAfterDiscount,
      cgstAmount: cgst,
      sgstAmount: sgst,
      igstAmount: igst,
      cessAmount: adjustedCess,
      shippingCharges: shippingCharges,
      packagingCharges: packagingCharges,
      tcsAmount: tcsAmount,
      roundOffAmount: roundOff,
      grandTotal: roundedTotal,
      isInterState: isInterState,
    );
  }
}
