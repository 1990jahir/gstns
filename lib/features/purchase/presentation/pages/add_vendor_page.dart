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
import '../../../../core/widgets/global_input_field.dart';
import '../../../../core/widgets/global_loader.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/purchase_provider.dart';

/// Modern Add Vendor / Supplier Page with GSTIN auto-fill and live Apidog `/api/v1/vendors` API + fallback.
class AddVendorPage extends ConsumerStatefulWidget {
  const AddVendorPage({super.key});

  @override
  ConsumerState<AddVendorPage> createState() => _AddVendorPageState();
}

class _AddVendorPageState extends ConsumerState<AddVendorPage> {
  final _formKey = GlobalKey<FormState>();

  final _gstinController = TextEditingController();
  final _vendorNameController = TextEditingController();
  final _tradeNameController = TextEditingController();
  final _panController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _bankAccountController = TextEditingController();
  final _ifscController = TextEditingController();

  bool _isLookingUpGstin = false;

  @override
  void dispose() {
    _gstinController.dispose();
    _vendorNameController.dispose();
    _tradeNameController.dispose();
    _panController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _bankAccountController.dispose();
    _ifscController.dispose();
    super.dispose();
  }

  Future<void> _onVerifyGstin() async {
    final gstin = _gstinController.text.trim().toUpperCase();
    if (gstin.length != 15) {
      context.showSnackBar('Please enter a 15-character GSTIN', isError: true);
      return;
    }

    setState(() => _isLookingUpGstin = true);
    try {
      final res = await ref.read(authRepositoryProvider).lookupAuthenticatedGstin(gstin);
      if (!mounted) return;
      setState(() => _isLookingUpGstin = false);

      if (res.isSuccess && res.data != null) {
        final data = res.data!;
        setState(() {
          _vendorNameController.text = data.effectiveCompanyName;
          _tradeNameController.text = data.tradeName.isNotEmpty
              ? data.tradeName
              : data.effectiveCompanyName;
          _panController.text =
              data.pan.isNotEmpty ? data.pan : gstin.substring(2, 12);
          if (data.address.line1.isNotEmpty) {
            _addressController.text = data.address.line1;
          }
          if (data.address.city.isNotEmpty) {
            _cityController.text = data.address.city;
          }
          if (data.address.state.isNotEmpty) {
            _stateController.text = data.address.state;
          }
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

    final gstin = _gstinController.text.trim().toUpperCase();
    final fullName = _vendorNameController.text.trim();
    final nameParts = fullName.split(RegExp(r'\s+'));
    final firstName = nameParts.isNotEmpty ? nameParts.first : fullName;
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '-';

    final payload = <String, dynamic>{
      'gst_treatment_id': gstin.length == 15 ? 1 : 3,
      'contact_type': 'business',
      'first_name': firstName,
      'last_name': lastName,
      'company_name': fullName,
      if (_tradeNameController.text.trim().isNotEmpty)
        'trade_name': _tradeNameController.text.trim(),
      if (gstin.isNotEmpty) 'gstin': gstin,
      if (_panController.text.trim().isNotEmpty)
        'pan': _panController.text.trim().toUpperCase(),
      if (_emailController.text.trim().isNotEmpty)
        'email': _emailController.text.trim(),
      if (_phoneController.text.trim().isNotEmpty)
        'mobile': _phoneController.text.trim(),
      'state_name': _stateController.text.trim().isNotEmpty
          ? _stateController.text.trim()
          : 'Maharashtra',
      'billing_address': {
        'line1': _addressController.text.trim().isNotEmpty
            ? _addressController.text.trim()
            : 'Industrial Estate',
        if (_cityController.text.trim().isNotEmpty)
          'city': _cityController.text.trim(),
        'place': _cityController.text.trim().isNotEmpty
            ? _cityController.text.trim()
            : (_stateController.text.trim().isNotEmpty
                ? _stateController.text.trim()
                : 'Mumbai'),
        'state_id': 27,
        'pincode': '400001',
      },
      'opening_balance': {
        'amount': 0.0,
        'type': 'cr',
        'date': DateTime.now().toIso8601String().split('T').first,
      },
    };

    GlobalLoader.show(context, message: 'Saving vendor...');
    final ok = await ref.read(vendorNotifierProvider.notifier).createVendor(payload);
    if (!mounted) return;
    GlobalLoader.hide(context);

    final st = ref.read(vendorNotifierProvider);
    if (ok) {
      context.showSnackBar(
        st.statusMessage ?? 'Vendor "$fullName" added successfully!',
      );
      context.pop();
    } else {
      context.showSnackBar(
        st.errorMessage ?? 'Failed to add vendor',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: 62,
        titleSpacing: 0,
        leading: AppBackButton.appBarLeading(context, onTap: () => context.pop()),
        title: Text(
          StringManager.addVendor,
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
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: ElevatedButton(
            onPressed: _onSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorManager.primaryGreen,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text(
              'Save Vendor',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: 'Inter'),
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // GSTIN & Legal Identity Card
              _buildCard(
                title: 'GST & Legal Identity',
                isDark: isDark,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: GlobalInputField(
                          label: 'Supplier GSTIN',
                          hintText: 'e.g. 27AAACT2727Q1ZW',
                          prefixIcon: Icons.badge_outlined,
                          controller: _gstinController,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          onPressed: _isLookingUpGstin ? null : _onVerifyGstin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorManager.primaryGreen,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                            child: _isLookingUpGstin
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Text('Autofill', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                  if (_isLookingUpGstin) const GstinLookupSkeletonCard(),
                  const SizedBox(height: 14),
                  GlobalInputField(
                    label: 'Vendor / Company Name *',
                    hintText: 'e.g. Tata Steel Limited',
                    prefixIcon: Icons.apartment_rounded,
                    controller: _vendorNameController,
                    validator: (v) => v == null || v.trim().isEmpty ? 'Company name required' : null,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: GlobalInputField(
                          label: 'Trade Name',
                          hintText: 'e.g. Tata Steel',
                          prefixIcon: Icons.storefront_rounded,
                          controller: _tradeNameController,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlobalInputField(
                          label: 'PAN Number',
                          hintText: 'e.g. AAACT2727Q',
                          prefixIcon: Icons.credit_card_rounded,
                          controller: _panController,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Contact Details Card
              _buildCard(
                title: 'Contact Details',
                isDark: isDark,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: GlobalInputField(
                          label: 'Phone / Mobile *',
                          hintText: '9820012345',
                          prefixIcon: Icons.phone_android_rounded,
                          keyboardType: TextInputType.phone,
                          controller: _phoneController,
                          validator: (v) => v == null || v.trim().isEmpty ? 'Phone required' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlobalInputField(
                          label: 'Official Email',
                          hintText: 'supplies@tatasteel.com',
                          prefixIcon: Icons.mail_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                          controller: _emailController,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  GlobalInputField(
                    label: 'Billing Address',
                    hintText: 'Factory / Office Street Address',
                    prefixIcon: Icons.location_on_outlined,
                    controller: _addressController,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: GlobalInputField(
                          label: 'City',
                          hintText: 'e.g. Mumbai',
                          prefixIcon: Icons.location_city_rounded,
                          controller: _cityController,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlobalInputField(
                          label: 'State',
                          hintText: 'e.g. Maharashtra',
                          prefixIcon: Icons.map_rounded,
                          controller: _stateController,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Bank Accounts for Payments
              _buildCard(
                title: 'Settlement Bank Account',
                isDark: isDark,
                children: [
                  GlobalInputField(
                    label: 'Bank Account Number',
                    hintText: 'e.g. 50200012345678',
                    prefixIcon: Icons.account_balance_outlined,
                    controller: _bankAccountController,
                  ),
                  const SizedBox(height: 14),
                  GlobalInputField(
                    label: 'IFSC Code',
                    hintText: 'e.g. HDFC0001234',
                    prefixIcon: Icons.qr_code_rounded,
                    controller: _ifscController,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required String title, required List<Widget> children, required bool isDark}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

