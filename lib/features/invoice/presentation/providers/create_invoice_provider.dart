import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/res/color_manager.dart';
import '../../data/models/invoice_draft_models.dart';
import 'invoice_provider.dart';

/// Immutable Riverpod state holding the Create Invoice draft & live GST totals matching gstsof.com/user/bills/create.
class CreateInvoiceState {
  final String supplyType; // Inward | Outward
  final String subType; // Supply | Export | Job Work | ...
  final String documentType; // Tax Invoice | Bill of Supply | ...
  final InvoiceTaxType taxType; // Exclude Tax | Include Tax
  final String placeOfSupply;
  final bool isWalkInCustomer;
  final bool sameAsBilling;
  final String paymentTerms;
  final List<InvoiceLineItem> items;
  final double shippingCharges;
  final double packagingCharges;
  final double extraDiscount;
  final double tcsAmount;
  final bool autoRoundOff;
  final bool reverseCharge;
  final bool transportExpanded;
  final String selectedTransporter;
  final bool partBExpanded;
  final String transportMode; // Road | Rail | Air | Ship
  final String vehicleType; // Regular | Over Dimensional Cargo
  final String transactionType; // Regular | Bill To - Ship To | ...
  final bool paymentExpanded;
  final String paymentStatus;
  final String paymentMode;
  final String selectedBankName;
  final bool includeSignatory;
  final bool isSubmitting;

  const CreateInvoiceState({
    this.supplyType = 'Outward',
    this.subType = 'Supply',
    this.documentType = 'Tax Invoice',
    this.taxType = InvoiceTaxType.excludeTax,
    this.placeOfSupply = 'Uttarakhand (05)',
    this.isWalkInCustomer = false,
    this.sameAsBilling = true,
    this.paymentTerms = 'Net 15 Days',
    this.items = const [
      InvoiceLineItem(
        id: 'init-1',
        name: 'Circuit Breaker 16A 3-Phase',
        hsn: '8536',
        stockInHand: '142 Pcs',
        quantity: 10,
        unit: 'Pcs',
        rate: 1850,
        discountType: InvoiceDiscountType.percent,
        discountValue: 0,
        taxRatePercent: 18,
      ),
    ],
    this.shippingCharges = 0,
    this.packagingCharges = 0,
    this.extraDiscount = 0,
    this.tcsAmount = 0,
    this.autoRoundOff = false,
    this.reverseCharge = false,
    this.transportExpanded = true,
    this.selectedTransporter = 'Please Select',
    this.partBExpanded = true,
    this.transportMode = 'Road',
    this.vehicleType = 'Regular',
    this.transactionType = 'Regular',
    this.paymentExpanded = false,
    this.paymentStatus = 'Unpaid',
    this.paymentMode = 'NEFT / RTGS',
    this.selectedBankName = 'HDFC Bank - Current A/C',
    this.includeSignatory = true,
    this.isSubmitting = false,
  });

  bool get isBillOfSupply => documentType == 'Bill of Supply';

  InvoiceDraftTotals get totals => InvoiceDraftTotals.compute(
        items: items,
        placeOfSupply: placeOfSupply,
        isBillOfSupply: isBillOfSupply,
        taxType: taxType,
        extraDiscount: extraDiscount,
        shippingCharges: shippingCharges,
        packagingCharges: packagingCharges,
        tcsAmount: tcsAmount,
        autoRoundOff: autoRoundOff,
      );

  CreateInvoiceState copyWith({
    String? supplyType,
    String? subType,
    String? documentType,
    InvoiceTaxType? taxType,
    String? placeOfSupply,
    bool? isWalkInCustomer,
    bool? sameAsBilling,
    String? paymentTerms,
    List<InvoiceLineItem>? items,
    double? shippingCharges,
    double? packagingCharges,
    double? extraDiscount,
    double? tcsAmount,
    bool? autoRoundOff,
    bool? reverseCharge,
    bool? transportExpanded,
    String? selectedTransporter,
    bool? partBExpanded,
    String? transportMode,
    String? vehicleType,
    String? transactionType,
    bool? paymentExpanded,
    String? paymentStatus,
    String? paymentMode,
    String? selectedBankName,
    bool? includeSignatory,
    bool? isSubmitting,
  }) {
    return CreateInvoiceState(
      supplyType: supplyType ?? this.supplyType,
      subType: subType ?? this.subType,
      documentType: documentType ?? this.documentType,
      taxType: taxType ?? this.taxType,
      placeOfSupply: placeOfSupply ?? this.placeOfSupply,
      isWalkInCustomer: isWalkInCustomer ?? this.isWalkInCustomer,
      sameAsBilling: sameAsBilling ?? this.sameAsBilling,
      paymentTerms: paymentTerms ?? this.paymentTerms,
      items: items ?? this.items,
      shippingCharges: shippingCharges ?? this.shippingCharges,
      packagingCharges: packagingCharges ?? this.packagingCharges,
      extraDiscount: extraDiscount ?? this.extraDiscount,
      tcsAmount: tcsAmount ?? this.tcsAmount,
      autoRoundOff: autoRoundOff ?? this.autoRoundOff,
      reverseCharge: reverseCharge ?? this.reverseCharge,
      transportExpanded: transportExpanded ?? this.transportExpanded,
      selectedTransporter: selectedTransporter ?? this.selectedTransporter,
      partBExpanded: partBExpanded ?? this.partBExpanded,
      transportMode: transportMode ?? this.transportMode,
      vehicleType: vehicleType ?? this.vehicleType,
      transactionType: transactionType ?? this.transactionType,
      paymentExpanded: paymentExpanded ?? this.paymentExpanded,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMode: paymentMode ?? this.paymentMode,
      selectedBankName: selectedBankName ?? this.selectedBankName,
      includeSignatory: includeSignatory ?? this.includeSignatory,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

/// StateNotifier managing CreateInvoicePage state, tax math, and invoice submission.
class CreateInvoiceNotifier extends StateNotifier<CreateInvoiceState> {
  final Ref _ref;

  CreateInvoiceNotifier(this._ref) : super(const CreateInvoiceState());

  void setSupplyType(String value) => state = state.copyWith(supplyType: value);
  void setSubType(String value) => state = state.copyWith(subType: value);
  void setDocumentType(String value) => state = state.copyWith(documentType: value);
  void setTaxType(InvoiceTaxType value) => state = state.copyWith(taxType: value);
  void setPlaceOfSupply(String value) => state = state.copyWith(placeOfSupply: value);
  void setWalkInCustomer(bool value) => state = state.copyWith(isWalkInCustomer: value);
  void setSameAsBilling(bool value) => state = state.copyWith(sameAsBilling: value);
  void setPaymentTerms(String value) => state = state.copyWith(paymentTerms: value);

  void setCharges({
    double? shippingCharges,
    double? packagingCharges,
    double? extraDiscount,
    double? tcsAmount,
  }) {
    state = state.copyWith(
      shippingCharges: shippingCharges,
      packagingCharges: packagingCharges,
      extraDiscount: extraDiscount,
      tcsAmount: tcsAmount,
    );
  }

  void setAutoRoundOff(bool value) => state = state.copyWith(autoRoundOff: value);
  void setReverseCharge(bool value) => state = state.copyWith(reverseCharge: value);
  void toggleTransportExpanded() => state = state.copyWith(transportExpanded: !state.transportExpanded);
  void setSelectedTransporter(String value) => state = state.copyWith(selectedTransporter: value);
  void togglePartBExpanded() => state = state.copyWith(partBExpanded: !state.partBExpanded);
  void setTransportMode(String value) => state = state.copyWith(transportMode: value);
  void setVehicleType(String value) => state = state.copyWith(vehicleType: value);
  void setTransactionType(String value) => state = state.copyWith(transactionType: value);
  void togglePaymentExpanded() => state = state.copyWith(paymentExpanded: !state.paymentExpanded);
  void setPaymentStatus(String value) => state = state.copyWith(paymentStatus: value);
  void setPaymentMode(String value) => state = state.copyWith(paymentMode: value);
  void setSelectedBankName(String value) => state = state.copyWith(selectedBankName: value);
  void setIncludeSignatory(bool value) => state = state.copyWith(includeSignatory: value);

  void upsertLineItem(InvoiceLineItem item, {int? replaceIndex}) {
    final updated = [...state.items];
    if (replaceIndex != null && replaceIndex >= 0 && replaceIndex < updated.length) {
      updated[replaceIndex] = item;
    } else {
      updated.add(item);
    }
    state = state.copyWith(items: updated);
  }

  void removeLineItem(int index) {
    final updated = [...state.items]..removeAt(index);
    state = state.copyWith(items: updated);
  }

  void updateItemQuantity(int index, double quantity) {
    final updated = [...state.items];
    updated[index] = updated[index].copyWith(quantity: quantity);
    state = state.copyWith(items: updated);
  }

  Future<void> saveInvoice({
    required String invoiceNo,
    required String invoiceDate,
    required String dueDate,
    required String customerName,
    required String gstin,
  }) async {
    state = state.copyWith(isSubmitting: true);
    final totals = state.totals;

    await Future.delayed(const Duration(milliseconds: 550));

    final currentList = _ref.read(invoicesProvider);
    final statusColor = switch (state.paymentStatus) {
      'Paid' => ColorManager.dashboardGreen,
      'Partially Paid' => Colors.blue,
      _ => Colors.orange,
    };

    final newInvoice = InvoiceModel(
      slNo: 1,
      invoiceNo: invoiceNo,
      date: invoiceDate,
      customerName: customerName,
      gstin: gstin.isEmpty ? 'URP (Unregistered)' : gstin,
      taxableAmount: formatInr(totals.taxableAmount),
      totalTax: formatInr(totals.totalTaxAndCess),
      invoiceAmount: formatInr(totals.grandTotal),
      status: state.paymentStatus,
      dueDate: dueDate,
      statusColor: statusColor,
    );

    final updated = [
      newInvoice,
      for (int i = 0; i < currentList.length; i++)
        InvoiceModel(
          slNo: i + 2,
          invoiceNo: currentList[i].invoiceNo,
          date: currentList[i].date,
          customerName: currentList[i].customerName,
          gstin: currentList[i].gstin,
          taxableAmount: currentList[i].taxableAmount,
          totalTax: currentList[i].totalTax,
          invoiceAmount: currentList[i].invoiceAmount,
          status: currentList[i].status,
          dueDate: currentList[i].dueDate,
          statusColor: currentList[i].statusColor,
        ),
    ];

    _ref.read(invoicesProvider.notifier).state = updated;
    state = state.copyWith(isSubmitting: false);
  }
}

final createInvoiceNotifierProvider =
    StateNotifierProvider.autoDispose<CreateInvoiceNotifier, CreateInvoiceState>((ref) {
  return CreateInvoiceNotifier(ref);
});
