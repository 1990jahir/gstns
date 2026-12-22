import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/string_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/global_input_field.dart';
import '../../../../core/widgets/global_loader.dart';
import '../../../../core/widgets/global_select_field.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/customer_provider.dart';

/// Modern Add Customer Page featuring organized professional card sections and GSTIN real-time verification.
class AddCustomerPage extends ConsumerStatefulWidget {
  const AddCustomerPage({super.key});

  @override
  ConsumerState<AddCustomerPage> createState() => _AddCustomerPageState();
}

class _AddCustomerPageState extends ConsumerState<AddCustomerPage> {
  final _formKey = GlobalKey<FormState>();

  final _gstinController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _companyController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _address1Controller = TextEditingController();
  final _address2Controller = TextEditingController();
  final _placeController = TextEditingController();
  final _cityController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _aadhaarController = TextEditingController();
  final _cinController = TextEditingController();
  final _openingBalanceController = TextEditingController(text: '0.00');

  String _gstTreatment = 'Registered Business - Regular';
  String _customerType = 'Business';
  String _title = 'Mr.';
  String _state = 'West Bengal';
  String _paymentTerms = 'Due on receipt';
  String _openingBalanceType = 'Dr';
  bool _tdsApplicable = false;
  bool _isLookingUpGstin = false;

  @override
  void dispose() {
    _gstinController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _companyController.dispose();
    _displayNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _address1Controller.dispose();
    _address2Controller.dispose();
    _placeController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    _aadhaarController.dispose();
    _cinController.dispose();
    _openingBalanceController.dispose();
    super.dispose();
  }

  void _onFetchGstin() async {
    if (_gstinController.text.isEmpty) {
      context.showSnackBar(StringManager.pleaseEnterGstinToVerify, isError: true);
      return;
    }
    setState(() => _isLookingUpGstin = true);
    try {
      final repository = ref.read(authRepositoryProvider);
      final res = await repository.lookupAuthenticatedGstin(_gstinController.text.trim());
      if (!mounted) return;
      setState(() => _isLookingUpGstin = false);

      if (res.isSuccess && res.data != null) {
        final data = res.data!;
        setState(() {
          _companyController.text = data.effectiveCompanyName;
          _address1Controller.text = data.address.line1;
          _address2Controller.text = data.address.line2;
          _placeController.text = data.address.place;
          _cityController.text = data.address.city;
          if (data.address.state.isNotEmpty) {
            _state = data.address.state;
          }
          _pincodeController.text = data.address.pincode;
        });
        context.showSnackBar(res.message);
      } else {
        context.showSnackBar(res.displayMessage, isError: true);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLookingUpGstin = false);
      context.showSnackBar(e.toString().replaceAll('ApiException: ', ''), isError: true);
    }
  }

  Future<void> _onSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final gstTreatmentId = switch (_gstTreatment) {
      'Registered Business - Regular' => 1,
      'Registered Business - Composition' => 2,
      'Unregistered Business' => 3,
      'Consumer' => 4,
      _ => 1,
    };

    final gstin = _gstinController.text.trim().toUpperCase();
    final payload = <String, dynamic>{
      'gst_treatment_id': gstTreatmentId,
      'contact_type': _customerType.toLowerCase() == 'individual' ? 'individual' : 'business',
      'title': _title,
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim(),
      if (_companyController.text.trim().isNotEmpty)
        'company_name': _companyController.text.trim(),
      if (gstin.isNotEmpty) 'gstin': gstin,
      if (_emailController.text.trim().isNotEmpty) 'email': _emailController.text.trim(),
      if (_mobileController.text.trim().isNotEmpty) 'mobile': _mobileController.text.trim(),
      'state_name': _state,
      'billing_address': {
        'line1': _address1Controller.text.trim().isNotEmpty
            ? _address1Controller.text.trim()
            : 'Main Street',
        if (_address2Controller.text.trim().isNotEmpty)
          'line2': _address2Controller.text.trim(),
        if (_cityController.text.trim().isNotEmpty) 'city': _cityController.text.trim(),
        'place': _placeController.text.trim().isNotEmpty
            ? _placeController.text.trim()
            : (_cityController.text.trim().isNotEmpty ? _cityController.text.trim() : _state),
        'state_id': 19,
        'pincode': _pincodeController.text.trim().isNotEmpty
            ? _pincodeController.text.trim()
            : '700001',
      },
      'opening_balance': {
        'amount': double.tryParse(_openingBalanceController.text.trim()) ?? 0.0,
        'type': _openingBalanceType.toLowerCase() == 'cr' ? 'cr' : 'dr',
        'date': DateTime.now().toIso8601String().split('T').first,
      },
      'tds': {'applicable': _tdsApplicable},
    };

    GlobalLoader.show(context, message: 'Saving customer...');
    final ok = await ref.read(customerNotifierProvider.notifier).createCustomer(payload);
    if (!mounted) return;
    GlobalLoader.hide(context);

    final st = ref.read(customerNotifierProvider);
    if (ok) {
      context.showSnackBar(st.statusMessage ?? 'Customer saved successfully!');
      context.pop();
    } else {
      context.showSnackBar(st.errorMessage ?? 'Failed to save customer', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF7F8FA),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: 62,
        titleSpacing: 0,
        leading: AppBackButton.appBarLeading(context, onTap: () => context.pop()),
        title: Text(
          'Add Customer',
          style: getBoldStyle(
            fontSize: FontManager.s18,
            color: isDark ? ColorManager.darkTextPrimary : ColorManager.lightTextPrimary,
          ),
        ),
        backgroundColor: isDark ? ColorManager.darkCard : Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => context.pop(),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              // Section 1: GST & Business Info
              _buildSectionCard(
                title: 'GST & Business Treatment',
                isDark: isDark,
                children: [
                  GlobalSelectField(
                    label: 'GST Treatment *',
                    hintText: 'Select GST Treatment',
                    value: _gstTreatment,
                    items: const [
                      'Registered Business - Regular',
                      'Registered Business - Composition',
                      'Unregistered Business',
                      'Consumer',
                    ],
                    onChanged: (val) => setState(() => _gstTreatment = val),
                  ),
                  const SizedBox(height: 16),
                  GlobalInputField(
                    label: 'GSTIN/UIN *',
                    hintText: '22AAAAA0000A1Z5',
                    controller: _gstinController,
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: _isLookingUpGstin ? null : _onFetchGstin,
                      icon: const Icon(Icons.sync_rounded,
                          size: 16, color: Colors.white),
                      label: Text(
                        _isLookingUpGstin
                            ? StringManager.verifyingGstin
                            : StringManager.verifyAndAutofillGstinBtn,
                        style: getBoldStyle(
                            fontSize: FontManager.s13, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange.shade700,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  if (_isLookingUpGstin) const GstinLookupSkeletonCard(),
                  const SizedBox(height: 16),
                  GlobalSelectField(
                    label: 'Customer Type *',
                    hintText: 'Select Customer Type',
                    value: _customerType,
                    items: const ['Business', 'Individual'],
                    onChanged: (val) => setState(() => _customerType = val),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Section 2: Personal & Company Name
              _buildSectionCard(
                title: 'Identity & Names',
                isDark: isDark,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 108,
                        child: GlobalSelectField(
                          label: 'Title',
                          hintText: 'Select',
                          value: _title,
                          items: const ['Mr.', 'Ms.', 'Mrs.', 'Dr.', 'M/s'],
                          onChanged: (val) => setState(() => _title = val),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlobalInputField(
                          label: 'First Name *',
                          hintText: 'First Name',
                          controller: _firstNameController,
                          validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: GlobalInputField(
                          label: 'Last Name *',
                          hintText: 'Last Name',
                          controller: _lastNameController,
                          validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlobalInputField(
                          label: 'Company Name *',
                          hintText: 'Company Name',
                          controller: _companyController,
                          validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GlobalInputField(
                    label: 'Display Name',
                    hintText: 'Display Name on Invoices',
                    controller: _displayNameController,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Section 3: Contact Info
              _buildSectionCard(
                title: 'Contact Details',
                isDark: isDark,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: GlobalInputField(
                          label: 'Email Address',
                          hintText: 'client@example.com',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlobalInputField(
                          label: 'Mobile No.',
                          hintText: '9876543210',
                          controller: _mobileController,
                          keyboardType: TextInputType.phone,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Section 4: Address
              _buildSectionCard(
                title: 'Billing Address',
                isDark: isDark,
                children: [
                  GlobalInputField(
                    label: 'Address Line 1 *',
                    hintText: 'Street address, building, etc.',
                    controller: _address1Controller,
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  GlobalInputField(
                    label: 'Address Line 2 (Optional)',
                    hintText: 'Apartment, suite, unit, etc.',
                    controller: _address2Controller,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: GlobalInputField(
                          label: 'Place *',
                          hintText: 'Place',
                          controller: _placeController,
                          validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlobalInputField(
                          label: 'City',
                          hintText: 'City',
                          controller: _cityController,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: GlobalSelectField(
                          label: 'State *',
                          hintText: 'Select State',
                          value: _state,
                          items: const ['West Bengal', 'Delhi', 'Maharashtra', 'Karnataka', 'Tamil Nadu', 'Uttar Pradesh'],
                          onChanged: (val) => setState(() => _state = val),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlobalInputField(
                          label: 'Pincode *',
                          hintText: '700001',
                          controller: _pincodeController,
                          keyboardType: TextInputType.number,
                          validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Section 5: Financials & Opening Balance
              _buildSectionCard(
                title: 'Financials & Opening Balance',
                isDark: isDark,
                children: [
                  GlobalSelectField(
                    label: 'Payment Terms',
                    hintText: 'Select Payment Terms',
                    value: _paymentTerms,
                    items: const ['Due on receipt', 'Net 15', 'Net 30', 'Net 45', 'Net 60'],
                    onChanged: (val) => setState(() => _paymentTerms = val),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: GlobalInputField(
                          label: 'Opening Balance *',
                          hintText: '0.00',
                          controller: _openingBalanceController,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 112,
                        child: GlobalSelectField(
                          label: 'Type *',
                          hintText: 'Select',
                          value: _openingBalanceType,
                          items: const ['Dr', 'Cr'],
                          onChanged: (val) => setState(() => _openingBalanceType = val),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text('TDS Applicable:', style: getMediumStyle(fontSize: FontManager.s14, color: isDark ? ColorManager.darkTextPrimary : ColorManager.lightTextPrimary)),
                      const SizedBox(width: 16),
                      ChoiceChip(
                        label: const Text('Yes'),
                        selected: _tdsApplicable,
                        onSelected: (val) => setState(() => _tdsApplicable = true),
                        selectedColor: ColorManager.primaryGreen.withValues(alpha: 0.3),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('No'),
                        selected: !_tdsApplicable,
                        onSelected: (val) => setState(() => _tdsApplicable = false),
                        selectedColor: ColorManager.primaryGreen.withValues(alpha: 0.3),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Bottom Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: Colors.red.shade400),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text('Close', style: getBoldStyle(fontSize: FontManager.s15, color: Colors.red.shade600)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: CustomButton(
                      text: 'Save Customer',
                      icon: Icons.save_rounded,
                      onPressed: _onSave,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required bool isDark, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? ColorManager.darkBorder : Colors.grey.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: getBoldStyle(
              fontSize: FontManager.s16,
              color: ColorManager.primaryGreen,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}
