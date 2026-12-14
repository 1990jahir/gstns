import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/widgets/animated_segmented_tabs.dart';
import 'floating_label_input.dart';

class RegisterBusinessPane extends StatefulWidget {
  final TextEditingController gstinController;
  final TextEditingController companyController;
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final String accountType; // 'Registered' or 'Unregistered'
  final ValueChanged<String> onAccountTypeChanged;
  final bool isGstinVerified;
  final bool isVerifyingGstin;
  final VoidCallback onVerifyGstin;
  final String? gstinErrorMessage;
  final bool isGstinMessageOk;
  final String? companyErrorMessage;
  final String? firstNameErrorMessage;
  final String? lastNameErrorMessage;

  const RegisterBusinessPane({
    super.key,
    required this.gstinController,
    required this.companyController,
    required this.firstNameController,
    required this.lastNameController,
    required this.accountType,
    required this.onAccountTypeChanged,
    required this.isGstinVerified,
    required this.isVerifyingGstin,
    required this.onVerifyGstin,
    required this.gstinErrorMessage,
    required this.isGstinMessageOk,
    required this.companyErrorMessage,
    required this.firstNameErrorMessage,
    required this.lastNameErrorMessage,
  });

  @override
  State<RegisterBusinessPane> createState() => _RegisterBusinessPaneState();
}

class _RegisterBusinessPaneState extends State<RegisterBusinessPane> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRegistered = widget.accountType == 'Registered';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Segmented Control (Registered vs Unregistered) with smooth sliding pill
        AnimatedSegmentedTabs(
          height: 44,
          borderRadius: 12,
          selectedIndex: isRegistered ? 0 : 1,
          activeFillColor: ColorManager.dashboardGreen,
          onChanged: (idx) =>
              widget.onAccountTypeChanged(idx == 0 ? 'Registered' : 'Unregistered'),
          tabs: const [
            SegmentedTabItem(label: 'Registered'),
            SegmentedTabItem(label: 'Unregistered'),
          ],
        ),
        const SizedBox(height: 16),

        // GSTIN Input Field (Only if Registered) — smooth slide + size reveal
        AnimatedSize(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: isRegistered
              ? Column(
                  children: [
                    FloatingLabelInput(
                      controller: widget.gstinController,
                      label: 'GSTIN',
                      textCapitalization: TextCapitalization.characters,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(15),
                        UpperCaseTextFormatter(),
                      ],
                      keyboardType: TextInputType.text,
                      suffixWidth: 92,
                      validationState: widget.gstinErrorMessage != null
                          ? InputValidationState.error
                          : (widget.isGstinVerified
                              ? InputValidationState.valid
                              : InputValidationState.none),
                      messageText: widget.gstinErrorMessage,
                      isMessageOk: widget.isGstinMessageOk,
                      suffixWidget: SizedBox(
                        height: 34,
                        child: ElevatedButton(
                          onPressed: widget.isVerifyingGstin ||
                                  widget.gstinController.text.trim().length < 15
                              ? null
                              : widget.onVerifyGstin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorManager.dashboardGreen,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: isDark
                                ? const Color(0xFF334155)
                                : const Color(0xFFCBD5E1),
                            disabledForegroundColor:
                                isDark ? Colors.white38 : Colors.black38,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: widget.isVerifyingGstin
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  widget.isGstinVerified ? 'Verified ✓' : 'Verify',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'Inter',
                                  ),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                )
              : const SizedBox.shrink(),
        ),

        // Company Name
        FloatingLabelInput(
          controller: widget.companyController,
          label: 'Company Name',
          textCapitalization: TextCapitalization.words,
          validationState: widget.companyErrorMessage != null ? InputValidationState.error : InputValidationState.none,
          messageText: widget.companyErrorMessage,
        ),
        const SizedBox(height: 16),

        // First Name & Last Name in Row
        Row(
          children: [
            Expanded(
              child: FloatingLabelInput(
                controller: widget.firstNameController,
                label: 'First Name',
                textCapitalization: TextCapitalization.words,
                validationState: widget.firstNameErrorMessage != null ? InputValidationState.error : InputValidationState.none,
                messageText: widget.firstNameErrorMessage,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FloatingLabelInput(
                controller: widget.lastNameController,
                label: 'Last Name',
                textCapitalization: TextCapitalization.words,
                validationState: widget.lastNameErrorMessage != null ? InputValidationState.error : InputValidationState.none,
                messageText: widget.lastNameErrorMessage,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
