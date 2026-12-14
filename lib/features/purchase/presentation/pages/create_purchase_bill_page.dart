import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/string_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/global_input_field.dart';
import '../../../../core/widgets/global_select_field.dart';

/// Modern Create Purchase Bill / Inward Invoice Page matching website fields.
class CreatePurchaseBillPage extends StatefulWidget {
  const CreatePurchaseBillPage({super.key});

  @override
  State<CreatePurchaseBillPage> createState() => _CreatePurchaseBillPageState();
}

class _CreatePurchaseBillPageState extends State<CreatePurchaseBillPage> {
  final _formKey = GlobalKey<FormState>();

  final _supplierBillNoController = TextEditingController();
  final _billDateController = TextEditingController(text: '24/10/2026');
  final _dueDateController = TextEditingController(text: '07/11/2026');
  final _itemDescriptionController = TextEditingController();
  final _taxableAmountController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedVendor = 'TATA STEEL LIMITED';
  String _placeOfSupply = 'West Bengal (19)';
  String _taxRate = '18%';
  String _itcEligibility = 'Inputs (Raw Materials / Stock)';
  bool _reverseCharge = false;

  static const List<String> _vendors = [
    'TATA STEEL LIMITED',
    'ABB India Limited',
    'Schneider Electric India',
    'Siemens Healthcare Pvt Ltd',
  ];

  static const List<String> _states = [
    'West Bengal (19)',
    'Maharashtra (27)',
    'Delhi (07)',
    'Karnataka (29)',
    'Tamil Nadu (33)',
  ];

  static const List<String> _taxRates = ['0%', '5%', '12%', '18%', '28%'];

  static const List<String> _itcClassifications = [
    'Inputs (Raw Materials / Stock)',
    'Capital Goods (Machinery / Equipment)',
    'Input Services (Professional / Transport)',
    'Ineligible ITC (Section 17(5) Blocked Credit)',
  ];

  @override
  void dispose() {
    _supplierBillNoController.dispose();
    _billDateController.dispose();
    _dueDateController.dispose();
    _itemDescriptionController.dispose();
    _taxableAmountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onSave() {
    if (_formKey.currentState?.validate() ?? false) {
      context.showSnackBar('Purchase Bill "${_supplierBillNoController.text}" recorded successfully!');
      context.pop();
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
          StringManager.createPurchaseBill,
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
              StringManager.savePurchaseBill,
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
              // Vendor Selection
              GlobalSelectField(
                label: 'Vendor / Supplier *',
                hintText: 'Select Vendor / Supplier',
                value: _selectedVendor,
                items: _vendors,
                prefixIcon: Icons.storefront_outlined,
                onChanged: (val) => setState(() => _selectedVendor = val),
              ),
              const SizedBox(height: 16),

              // Supplier Bill No. & Date
              Row(
                children: [
                  Expanded(
                    child: GlobalInputField(
                      controller: _supplierBillNoController,
                      label: StringManager.supplierInvoiceNo,
                      hintText: 'e.g. TATA/2026/891',
                      prefixIcon: Icons.receipt_rounded,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return StringManager.fieldRequired;
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlobalInputField(
                      controller: _billDateController,
                      label: 'Bill Date *',
                      hintText: 'DD/MM/YYYY',
                      prefixIcon: Icons.calendar_today_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Place of Supply & Due Date
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: GlobalSelectField(
                      label: 'Place of Supply *',
                      hintText: 'Select Place of Supply',
                      value: _placeOfSupply,
                      items: _states,
                      prefixIcon: Icons.location_on_outlined,
                      onChanged: (val) => setState(() => _placeOfSupply = val),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlobalInputField(
                      controller: _dueDateController,
                      label: 'Payment Due Date',
                      hintText: 'DD/MM/YYYY',
                      prefixIcon: Icons.event_available_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Line Item Description
              GlobalInputField(
                controller: _itemDescriptionController,
                label: 'Goods / Material Description *',
                hintText: 'e.g. Hot Rolled Steel Coils (Grade A)',
                prefixIcon: Icons.category_rounded,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return StringManager.fieldRequired;
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Taxable Amount & GST Slab
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: GlobalInputField(
                      controller: _taxableAmountController,
                      label: 'Taxable Amount (₹) *',
                      hintText: 'e.g. 185000',
                      prefixIcon: Icons.currency_rupee_rounded,
                      keyboardType: TextInputType.number,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return StringManager.fieldRequired;
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlobalSelectField(
                      label: 'GST Tax Slab *',
                      hintText: 'Select Slab',
                      value: _taxRate,
                      items: _taxRates,
                      prefixIcon: Icons.percent_rounded,
                      onChanged: (val) => setState(() => _taxRate = val),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ITC Classification
              GlobalSelectField(
                label: StringManager.itcClassification,
                hintText: 'Select ITC Classification',
                value: _itcEligibility,
                items: _itcClassifications,
                prefixIcon: Icons.verified_outlined,
                onChanged: (val) => setState(() => _itcEligibility = val),
              ),
              const SizedBox(height: 16),

              // Reverse Charge (RCM) Toggle
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reverse Charge Mechanism (RCM)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          'Tax payable by recipient under Sec 9(3) / 9(4)',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    Switch(
                      value: _reverseCharge,
                      activeTrackColor: ColorManager.primaryGreen,
                      onChanged: (val) => setState(() => _reverseCharge = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Notes
              GlobalInputField(
                controller: _notesController,
                label: 'Remarks / Payment Notes',
                hintText: 'Add vendor instructions or bank account details...',
                prefixIcon: Icons.edit_note_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

