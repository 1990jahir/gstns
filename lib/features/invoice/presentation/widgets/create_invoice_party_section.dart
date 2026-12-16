import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/widgets/app_switch_tile.dart';
import '../../../../core/widgets/global_input_field.dart';
import '../../data/models/invoice_draft_models.dart';
import 'invoice_form_widgets.dart';

/// Supply Type, Sub Type, Document Type & Vendor/Customer Details section matching gstsof.com/user/bills/create.
class CreateInvoicePartySection extends StatelessWidget {
  final String supplyType;
  final String documentType;
  final String subType;
  final String placeOfSupply;
  final bool isWalkInCustomer;
  final bool sameAsBilling;
  final bool isInterState;
  final TextEditingController customerNameController;
  final TextEditingController gstinController;
  final TextEditingController billingAddressController;
  final TextEditingController shippingAddressController;
  final ValueChanged<String> onSupplyTypeChanged;
  final ValueChanged<String> onDocumentTypeChanged;
  final ValueChanged<String> onSubTypeChanged;
  final ValueChanged<String> onPlaceOfSupplyChanged;
  final ValueChanged<bool> onSameAsBillingChanged;
  final VoidCallback onPickCustomer;
  final VoidCallback onAddNewParty;
  final VoidCallback onVerifyGstin;

  static const List<String> _supplyTypes = ['Inward', 'Outward'];
  static const List<String> _subTypes = ['Supply', 'Export', 'Job Work', 'For Own Use', 'SKD/CKD/Lots', 'Others'];
  static const List<String> _docTypes = ['Tax Invoice', 'Bill of Supply', 'Delivery Challan', 'Credit Note', 'Debit Note'];

  const CreateInvoicePartySection({
    super.key,
    required this.supplyType,
    required this.documentType,
    required this.subType,
    required this.placeOfSupply,
    required this.isWalkInCustomer,
    required this.sameAsBilling,
    required this.isInterState,
    required this.customerNameController,
    required this.gstinController,
    required this.billingAddressController,
    required this.shippingAddressController,
    required this.onSupplyTypeChanged,
    required this.onDocumentTypeChanged,
    required this.onSubTypeChanged,
    required this.onPlaceOfSupplyChanged,
    required this.onSameAsBillingChanged,
    required this.onPickCustomer,
    required this.onAddNewParty,
    required this.onVerifyGstin,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isInward = supplyType == 'Inward';

    return InvoiceSectionCard(
      title: isInward ? 'Supply & Vendor Details' : 'Supply & Customer Details',
      subtitle: 'Supply Type, Sub Type, Document Type & Party lookup',
      icon: Icons.business_center_outlined,
      trailingBadge: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: ColorManager.dashboardGreen.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          isInterState ? 'IGST' : 'CGST+SGST',
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: ColorManager.dashboardGreen,
          ),
        ),
      ),
      children: [
        // Row 1: Supply Type, Sub Type, Document Type
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: InvoiceDropdownField(
                label: 'Supply Type *',
                value: supplyType,
                items: _supplyTypes,
                prefixIcon: Icons.swap_horiz_rounded,
                onChanged: (v) {
                  if (v != null) onSupplyTypeChanged(v);
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InvoiceDropdownField(
                label: 'Sub Type *',
                value: subType,
                items: _subTypes,
                onChanged: (v) {
                  if (v != null) onSubTypeChanged(v);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        InvoiceDropdownField(
          label: 'Document Type *',
          value: documentType,
          items: _docTypes,
          prefixIcon: Icons.description_outlined,
          onChanged: (v) {
            if (v != null) onDocumentTypeChanged(v);
          },
        ),
        const SizedBox(height: 14),

        // Dynamic Vendor Name * / Customer Name * + "+ Add Vendor / + Add Customer"
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isInward ? 'Vendor Name *' : 'Customer Name *',
              style: getMediumStyle(
                fontSize: FontManager.s13,
                color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF334155),
              ),
            ),
            InkWell(
              onTap: onAddNewParty,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add_circle_outline_rounded, size: 15, color: ColorManager.dashboardGreen),
                    const SizedBox(width: 4),
                    Text(
                      isInward ? 'Add Vendor' : 'Add Customer',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: ColorManager.dashboardGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        InkWell(
          onTap: onPickCustomer,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ColorManager.dashboardGreen.withValues(alpha: isDark ? 0.12 : 0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ColorManager.dashboardGreen.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: ColorManager.dashboardGreen,
                  child: Text(
                    customerNameController.text.isNotEmpty
                        ? customerNameController.text[0].toUpperCase()
                        : 'P',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isWalkInCustomer
                            ? (isInward ? 'Custom / URP Vendor' : 'Walk-in / Custom Customer')
                            : (customerNameController.text.isEmpty
                                ? 'PLEASE SELECT'
                                : customerNameController.text),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: getBoldStyle(
                          fontSize: FontManager.s14,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        gstinController.text.isEmpty
                            ? 'Unregistered / URP • Tap to select'
                            : 'GSTIN: ${gstinController.text} • Tap to switch',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down_rounded, color: ColorManager.dashboardGreen, size: 22),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        GlobalInputField(
          controller: customerNameController,
          label: isInward ? 'Vendor Legal Name *' : 'Customer Legal Name *',
          hintText: isInward ? 'Enter vendor name' : 'Enter customer name',
          prefixIcon: Icons.storefront_outlined,
          validator: (v) => v == null || v.trim().isEmpty ? 'Party name is required' : null,
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: GlobalInputField(
                controller: gstinController,
                label: 'GSTIN / UIN',
                hintText: '15-digit GSTIN (optional)',
                prefixIcon: Icons.verified_user_outlined,
                onChanged: (val) {
                  if (val.length >= 2) {
                    final inferred = stateFromGstin(val);
                    if (inferred != null && inferred != placeOfSupply) {
                      onPlaceOfSupplyChanged(inferred);
                    }
                  }
                },
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: onVerifyGstin,
                icon: const Icon(Icons.bolt_rounded, size: 17, color: Colors.white),
                label: const Text(
                  'Verify',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorManager.dashboardGreen,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        InvoiceDropdownField(
          label: 'Place of Supply (State & Code) *',
          value: placeOfSupply,
          items: kIndianGstStates,
          prefixIcon: Icons.location_on_outlined,
          onChanged: (v) {
            if (v != null) onPlaceOfSupplyChanged(v);
          },
        ),
        const SizedBox(height: 12),
        GlobalInputField(
          controller: billingAddressController,
          label: 'Billing Address',
          hintText: 'Street, City, State, Pincode',
          prefixIcon: Icons.home_work_outlined,
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Shipping address same as billing',
              style: getMediumStyle(
                fontSize: FontManager.s13,
                color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF475569),
              ),
            ),
            AppCompactSwitch(
              value: sameAsBilling,
              onChanged: onSameAsBillingChanged,
            ),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: !sameAsBilling
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: GlobalInputField(
                    controller: shippingAddressController,
                    label: 'Shipping / Consignee Address *',
                    hintText: 'Delivery site, Godown, City, Pincode',
                    prefixIcon: Icons.local_shipping_outlined,
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
