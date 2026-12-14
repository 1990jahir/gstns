import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/string_manager.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animated_list_item.dart';
import '../../../../core/widgets/global_loader.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../banking/presentation/providers/banking_provider.dart';
import '../../../customer/presentation/providers/customer_provider.dart';
import '../../../masters/presentation/providers/masters_provider.dart';
import '../../../purchase/presentation/providers/purchase_provider.dart';
import '../../data/models/invoice_draft_models.dart';
import '../providers/create_invoice_provider.dart';
import '../providers/invoice_provider.dart';
import '../widgets/create_invoice_bottom_bar.dart';
import '../widgets/create_invoice_charges_section.dart';
import '../widgets/create_invoice_dates_section.dart';
import '../widgets/create_invoice_header.dart';
import '../widgets/create_invoice_items_section.dart';
import '../widgets/create_invoice_party_section.dart';
import '../widgets/create_invoice_payment_section.dart';
import '../widgets/create_invoice_transport_section.dart';
import '../widgets/invoice_customer_sheet.dart';
import '../widgets/invoice_line_item_sheet.dart';
import '../widgets/invoice_preview_sheet.dart';

/// Multi-widget Create Invoice Page matching all fields of gstsof.com/user/bills/create
/// with modular widgets under `presentation/widgets/` and Riverpod `StateNotifier`.
class CreateInvoicePage extends ConsumerStatefulWidget {
  const CreateInvoicePage({super.key});

  @override
  ConsumerState<CreateInvoicePage> createState() => _CreateInvoicePageState();
}

class _CreateInvoicePageState extends ConsumerState<CreateInvoicePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _customerNameController;
  late final TextEditingController _gstinController;
  late final TextEditingController _billingAddressController;
  late final TextEditingController _shippingAddressController;

  late final TextEditingController _invoiceNoController;
  late final TextEditingController _invoiceDateController;
  late final TextEditingController _dueDateController;
  late final TextEditingController _poNumberController;

  late final TextEditingController _shippingChargeController;
  late final TextEditingController _notesController;

  late final TextEditingController _transporterIdController;
  late final TextEditingController _distanceController;
  late final TextEditingController _transportDocNoController;
  late final TextEditingController _transportDocDateController;
  late final TextEditingController _vehicleNoController;

  late final TextEditingController _amountReceivedController;
  late final TextEditingController _paymentRefController;
  late final TextEditingController _termsController;

  @override
  void initState() {
    super.initState();
    final nextSeq = (ref.read(invoicesProvider).length + 1).toString().padLeft(3, '0');

    _customerNameController = TextEditingController(text: 'GE T&D INDIA LIMITED');
    _gstinController = TextEditingController(text: '05AAACG2115R1ZN');
    _billingAddressController = TextEditingController(text: 'Plot 14, Industrial Estate, Haridwar, Uttarakhand');
    _shippingAddressController = TextEditingController();

    _invoiceNoController = TextEditingController(text: 'INV-2026-$nextSeq');
    _invoiceDateController = TextEditingController(text: '09/12/2026');
    _dueDateController = TextEditingController(text: '24/12/2026');
    _poNumberController = TextEditingController();

    _shippingChargeController = TextEditingController(text: '0.00');
    _notesController = TextEditingController();

    _transporterIdController = TextEditingController();
    _distanceController = TextEditingController(text: '0');
    _transportDocNoController = TextEditingController();
    _transportDocDateController = TextEditingController(text: '09/12/2026');
    _vehicleNoController = TextEditingController();

    _amountReceivedController = TextEditingController(text: '0');
    _paymentRefController = TextEditingController();
    _termsController = TextEditingController(
      text: '1. Goods once sold will not be taken back.\n2. Interest @ 18% p.a. applicable after due date.',
    );
  }

  @override
  void dispose() {
    for (final c in [
      _customerNameController,
      _gstinController,
      _billingAddressController,
      _shippingAddressController,
      _invoiceNoController,
      _invoiceDateController,
      _dueDateController,
      _poNumberController,
      _shippingChargeController,
      _notesController,
      _transporterIdController,
      _distanceController,
      _transportDocNoController,
      _transportDocDateController,
      _vehicleNoController,
      _amountReceivedController,
      _paymentRefController,
      _termsController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  double _num(TextEditingController c) => double.tryParse(c.text.replaceAll(',', '').trim()) ?? 0.0;

  void _recalculateDueDate(String paymentTerms) {
    final parts = _invoiceDateController.text.split('/');
    if (parts.length != 3) return;
    final d = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final y = int.tryParse(parts[2]);
    if (d == null || m == null || y == null) return;
    final days = switch (paymentTerms) {
      'Net 7 Days' => 7,
      'Net 15 Days' => 15,
      'Net 30 Days' => 30,
      'Net 45 Days' => 45,
      _ => 0,
    };
    final due = DateTime(y, m, d).add(Duration(days: days));
    setState(() {
      _dueDateController.text =
          '${due.day.toString().padLeft(2, '0')}/${due.month.toString().padLeft(2, '0')}/${due.year}';
    });
  }

  void _onSupplyTypeChanged(String supplyType, CreateInvoiceNotifier notifier) {
    notifier.setSupplyType(supplyType);
    if (supplyType == 'Inward') {
      final vendors = ref.read(vendorsListProvider);
      if (vendors.isNotEmpty) {
        final v = vendors.first;
        _customerNameController.text = v.vendorName;
        _gstinController.text = v.gstin;
        _billingAddressController.text = '${v.tradeName}, ${v.state}';
        final inferred = stateFromGstin(v.gstin);
        if (inferred != null) notifier.setPlaceOfSupply(inferred);
      }
    } else {
      final customers = ref.read(customerListProvider);
      if (customers.isNotEmpty) {
        final c = customers.first;
        _customerNameController.text = c.customerName;
        _gstinController.text = c.gstin;
        _billingAddressController.text = '${c.companyName}, ${c.state}';
        final inferred = stateFromGstin(c.gstin);
        if (inferred != null) notifier.setPlaceOfSupply(inferred);
      }
    }
    setState(() {});
  }

  void _openPartyPicker(CreateInvoiceState state, CreateInvoiceNotifier notifier) {
    InvoiceCustomerSheet.show(
      context,
      isInward: state.supplyType == 'Inward',
      customers: ref.read(customerListProvider),
      vendors: ref.read(vendorsListProvider),
      selectedName: _customerNameController.text,
      onSelectParty: (party) {
        notifier.setWalkInCustomer(false);
        _customerNameController.text = party.name;
        _gstinController.text = party.gstin;
        _billingAddressController.text = '${party.subTitle}, ${party.state}';
        if (kIndianGstStates.contains(party.state)) {
          notifier.setPlaceOfSupply(party.state);
        } else {
          final inferred = stateFromGstin(party.gstin);
          if (inferred != null) notifier.setPlaceOfSupply(inferred);
        }
        setState(() {});
      },
      onUseWalkIn: () {
        notifier.setWalkInCustomer(true);
        _customerNameController.clear();
        _gstinController.clear();
        _billingAddressController.clear();
        notifier.setPlaceOfSupply(kSellerGstState);
        setState(() {});
      },
    );
  }

  Future<void> _verifyGstin(CreateInvoiceNotifier notifier) async {
    final gstin = _gstinController.text.trim();
    if (gstin.length != 15) {
      context.showSnackBar(StringManager.gstinLengthError, isError: true);
      return;
    }
    final inferredState = stateFromGstin(gstin);
    GlobalLoader.show(context, message: StringManager.verifyingGstin);
    try {
      final res = await ref.read(authRepositoryProvider).verifyGstin(gstin);
      if (!mounted) return;
      GlobalLoader.hide(context);
      if (res['status'] == 'success' && res['data'] != null) {
        final data = res['data'];
        final name = (data['company_name'] ?? data['name'] ?? '').toString();
        final addr = (data['address'] ?? '').toString();
        if (name.isNotEmpty) _customerNameController.text = name;
        if (addr.isNotEmpty) _billingAddressController.text = addr;
        if (inferredState != null) notifier.setPlaceOfSupply(inferredState);
        setState(() {});
        context.showSnackBar(StringManager.gstinVerifiedAutofilled);
      } else {
        if (inferredState != null) notifier.setPlaceOfSupply(inferredState);
        context.showSnackBar(res['message'] ?? 'GSTIN state detected locally');
      }
    } catch (_) {
      if (!mounted) return;
      GlobalLoader.hide(context);
      if (inferredState != null) {
        notifier.setPlaceOfSupply(inferredState);
        context.showSnackBar('Place of supply set to $inferredState');
      } else {
        context.showSnackBar('Could not reach GSTIN server; enter details manually', isError: true);
      }
    }
  }

  void _openItemSheet(CreateInvoiceState state, CreateInvoiceNotifier notifier, {int? replaceIndex}) {
    InvoiceLineItemSheet.show(
      context,
      catalogItems: ref.read(goodsListProvider),
      existingItem: replaceIndex != null ? state.items[replaceIndex] : null,
      taxType: state.taxType,
      isBillOfSupply: state.isBillOfSupply,
      onSaveItem: (saved) => notifier.upsertLineItem(saved, replaceIndex: replaceIndex),
    );
  }

  void _openPreview(CreateInvoiceState state) {
    InvoicePreviewSheet.show(
      context,
      documentType: state.documentType,
      supplyType: '${state.supplyType} • ${state.subType}',
      invoiceNo: _invoiceNoController.text.trim().isEmpty ? 'DRAFT' : _invoiceNoController.text.trim(),
      invoiceDate: _invoiceDateController.text,
      dueDate: _dueDateController.text,
      customerName: _customerNameController.text.trim().isEmpty
          ? 'Walk-in Party'
          : _customerNameController.text.trim(),
      customerGstin: _gstinController.text.trim(),
      placeOfSupply: state.placeOfSupply,
      billingAddress: _billingAddressController.text.trim(),
      bankSummary: state.selectedBankName,
      notes: _notesController.text.trim(),
      reverseCharge: state.reverseCharge,
      taxType: state.taxType,
      items: state.items,
      totals: state.totals,
    );
  }

  Future<void> _onSave(CreateInvoiceState state, CreateInvoiceNotifier notifier) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (state.items.isEmpty) {
      context.showSnackBar('Please add at least one item row', isError: true);
      return;
    }

    await notifier.saveInvoice(
      invoiceNo: _invoiceNoController.text.trim(),
      invoiceDate: _invoiceDateController.text.trim(),
      dueDate: _dueDateController.text.trim(),
      customerName: _customerNameController.text.trim(),
      gstin: _gstinController.text.trim(),
    );

    if (!mounted) return;
    context.showSnackBar('${state.documentType} ${_invoiceNoController.text.trim()} saved successfully!');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(createInvoiceNotifierProvider);
    final notifier = ref.read(createInvoiceNotifierProvider.notifier);
    final totals = state.totals;
    final transporters = ref.watch(transportersListProvider);
    final bankAccounts = ref.watch(bankAccountsProvider);

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      bottomNavigationBar: CreateInvoiceBottomBar(
        itemCount: state.items.length,
        grandTotal: totals.grandTotal,
        isLoading: state.isSubmitting,
        onPreview: () => _openPreview(state),
        onSave: () => _onSave(state, notifier),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            CreateInvoiceHeader(
              documentType: state.documentType,
              invoiceNo: _invoiceNoController.text,
              isInterState: totals.isInterState,
              onPreviewTap: () => _openPreview(state),
            ),
            Expanded(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                      child: CreateInvoiceSummaryHero(
                        supplyType: state.supplyType,
                        totals: totals,
                        isBillOfSupply: state.isBillOfSupply,
                        onSupplyTypeChanged: (t) => _onSupplyTypeChanged(t, notifier),
                      ),
                    ),
                  ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  AnimatedListItem(
                    index: 0,
                    child: CreateInvoicePartySection(
                      supplyType: state.supplyType,
                      documentType: state.documentType,
                      subType: state.subType,
                      placeOfSupply: state.placeOfSupply,
                      isWalkInCustomer: state.isWalkInCustomer,
                      sameAsBilling: state.sameAsBilling,
                      isInterState: totals.isInterState,
                      customerNameController: _customerNameController,
                      gstinController: _gstinController,
                      billingAddressController: _billingAddressController,
                      shippingAddressController: _shippingAddressController,
                      onSupplyTypeChanged: (t) => _onSupplyTypeChanged(t, notifier),
                      onDocumentTypeChanged: notifier.setDocumentType,
                      onSubTypeChanged: notifier.setSubType,
                      onPlaceOfSupplyChanged: notifier.setPlaceOfSupply,
                      onSameAsBillingChanged: notifier.setSameAsBilling,
                      onPickCustomer: () => _openPartyPicker(state, notifier),
                      onAddNewParty: () => context.push(
                        state.supplyType == 'Inward' ? AppRouter.addVendor : AppRouter.addCustomer,
                      ),
                      onVerifyGstin: () => _verifyGstin(notifier),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedListItem(
                    index: 1,
                    child: CreateInvoiceDatesSection(
                      invoiceNoController: _invoiceNoController,
                      invoiceDateController: _invoiceDateController,
                      dueDateController: _dueDateController,
                      poNumberController: _poNumberController,
                      taxType: state.taxType,
                      paymentTerms: state.paymentTerms,
                      onTaxTypeChanged: notifier.setTaxType,
                      onPaymentTermsChanged: (terms) {
                        notifier.setPaymentTerms(terms);
                        _recalculateDueDate(terms);
                      },
                      onInvoiceNoChanged: () => setState(() {}),
                      onInvoiceDatePicked: () => _recalculateDueDate(state.paymentTerms),
                      onDatePicked: () => setState(() {}),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedListItem(
                    index: 2,
                    child: CreateInvoiceItemsSection(
                      items: state.items,
                      taxType: state.taxType,
                      totals: totals,
                      isBillOfSupply: state.isBillOfSupply,
                      onAddItem: () => _openItemSheet(state, notifier),
                      onEditItem: (i) => _openItemSheet(state, notifier, replaceIndex: i),
                      onDeleteItem: notifier.removeLineItem,
                      onQuantityChanged: notifier.updateItemQuantity,
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedListItem(
                    index: 3,
                    child: CreateInvoiceChargesSection(
                      notesController: _notesController,
                      shippingChargeController: _shippingChargeController,
                      taxType: state.taxType,
                      autoRoundOff: state.autoRoundOff,
                      reverseCharge: state.reverseCharge,
                      isBillOfSupply: state.isBillOfSupply,
                      totals: totals,
                      onChargesChanged: () => notifier.setCharges(
                        shippingCharges: _num(_shippingChargeController),
                      ),
                      onAutoRoundOffChanged: notifier.setAutoRoundOff,
                      onReverseChargeChanged: notifier.setReverseCharge,
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedListItem(
                    index: 4,
                    child: CreateInvoiceTransportSection(
                      transportExpanded: state.transportExpanded,
                      partBExpanded: state.partBExpanded,
                      needsEway: totals.grandTotal >= 50000,
                      selectedTransporter: state.selectedTransporter,
                      transportMode: state.transportMode,
                      vehicleType: state.vehicleType,
                      transactionType: state.transactionType,
                      transporters: transporters,
                      transporterIdController: _transporterIdController,
                      distanceController: _distanceController,
                      transportDocNoController: _transportDocNoController,
                      transportDocDateController: _transportDocDateController,
                      vehicleNoController: _vehicleNoController,
                      onToggleTransport: notifier.toggleTransportExpanded,
                      onTogglePartB: notifier.togglePartBExpanded,
                      onTransporterChanged: (name) {
                        notifier.setSelectedTransporter(name);
                        final match = transporters.where((t) => t.name == name).firstOrNull;
                        _transporterIdController.text = match?.transporterId ?? '';
                      },
                      onTransportModeChanged: notifier.setTransportMode,
                      onVehicleTypeChanged: notifier.setVehicleType,
                      onTransactionTypeChanged: notifier.setTransactionType,
                      onManageTransporter: () => context.push(AppRouter.transporters),
                      onSearchPinDistance: () {
                        _distanceController.text = '120';
                        context.showSnackBar('Estimated Pin-to-Pin distance: 120 KM');
                      },
                      onVehicleTooltipTap: () => context.showSnackBar(
                        'Enter vehicle number without spaces (e.g. WB26B8891 or TR00000000)',
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedListItem(
                    index: 5,
                    child: CreateInvoicePaymentSection(
                      isExpanded: state.paymentExpanded,
                      paymentStatus: state.paymentStatus,
                      paymentMode: state.paymentMode,
                      selectedBankName: state.selectedBankName,
                      includeSignatory: state.includeSignatory,
                      bankAccounts: bankAccounts,
                      amountReceivedController: _amountReceivedController,
                      paymentRefController: _paymentRefController,
                      termsController: _termsController,
                      onToggleExpand: notifier.togglePaymentExpanded,
                      onPaymentStatusChanged: (status) {
                        notifier.setPaymentStatus(status);
                        if (status == 'Paid') {
                          _amountReceivedController.text = totals.grandTotal.toStringAsFixed(2);
                        } else if (status == 'Unpaid') {
                          _amountReceivedController.text = '0';
                        }
                      },
                      onPaymentModeChanged: notifier.setPaymentMode,
                      onBankChanged: notifier.setSelectedBankName,
                      onSignatoryChanged: notifier.setIncludeSignatory,
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    ],
  ),
      ),
    );
  }
}
