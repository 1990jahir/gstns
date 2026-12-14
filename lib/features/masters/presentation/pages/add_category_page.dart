import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/string_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_switch_tile.dart';
import '../../../../core/widgets/global_input_field.dart';
import '../../../../core/widgets/global_select_field.dart';

/// Modern Add Item Category / Group Page matching website fields.
class AddCategoryPage extends StatefulWidget {
  const AddCategoryPage({super.key});

  @override
  State<AddCategoryPage> createState() => _AddCategoryPageState();
}

class _AddCategoryPageState extends State<AddCategoryPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _hsnController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _parentCategory = 'Primary (Top Level)';
  String _defaultTaxSlab = '18%';
  bool _isActive = true;

  static const List<String> _parentCategories = [
    'Primary (Top Level)',
    'Finished Goods',
    'Raw Materials',
    'Electrical & Electronics',
    'Hardware & Fasteners',
    'Services & AMC',
  ];

  static const List<String> _taxSlabs = ['0%', '5%', '12%', '18%', '28%'];

  @override
  void dispose() {
    _nameController.dispose();
    _hsnController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _onSave() {
    if (_formKey.currentState?.validate() ?? false) {
      context.showSnackBar('Category "${_nameController.text}" created successfully!');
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
          StringManager.addCategory,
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
              StringManager.saveCategory,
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
              // Category Name
              GlobalInputField(
                controller: _nameController,
                label: StringManager.categoryName,
                hintText: StringManager.categoryNameHint,
                prefixIcon: Icons.category_rounded,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return StringManager.fieldRequired;
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Parent Category Selector
              GlobalSelectField(
                label: StringManager.parentCategory,
                hintText: 'Select Parent Category',
                value: _parentCategory,
                items: _parentCategories,
                prefixIcon: Icons.account_tree_outlined,
                onChanged: (val) => setState(() => _parentCategory = val),
              ),
              const SizedBox(height: 16),

              // Default HSN / SAC
              GlobalInputField(
                controller: _hsnController,
                label: StringManager.defaultHsn,
                hintText: StringManager.defaultHsnHint,
                prefixIcon: Icons.tag_rounded,
              ),
              const SizedBox(height: 16),

              // Default Tax Slab
              GlobalSelectField(
                label: 'Default GST Tax Slab',
                hintText: 'Select GST Tax Slab',
                value: _defaultTaxSlab,
                items: _taxSlabs,
                itemLabelBuilder: (t) => '$t GST',
                prefixIcon: Icons.percent_rounded,
                onChanged: (val) => setState(() => _defaultTaxSlab = val),
              ),
              const SizedBox(height: 16),

              // Description
              GlobalInputField(
                controller: _descriptionController,
                label: 'Description / Remarks',
                hintText: 'Enter category notes or scope...',
                prefixIcon: Icons.description_rounded,
              ),
              const SizedBox(height: 16),

              // Active Status Switch (shared compact design-system toggle)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                  ),
                ),
                child: AppSwitchTile(
                  title: 'Category Status',
                  subtitle: _isActive
                      ? 'Active for billing and products'
                      : 'Disabled (Hidden in lists)',
                  value: _isActive,
                  onChanged: (val) => setState(() => _isActive = val),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

