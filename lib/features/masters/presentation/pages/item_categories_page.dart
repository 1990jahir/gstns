import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/string_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animated_list_item.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../providers/masters_provider.dart';
import '../widgets/category_card.dart';

/// Dashboard-inspired Item Categories & Groups Page connected to Riverpod.
class ItemCategoriesPage extends ConsumerWidget {
  const ItemCategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categories = ref.watch(categoriesListProvider);

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_item_categories',
        onPressed: () => context.push(AppRouter.addCategory),
        backgroundColor: ColorManager.primaryGreen,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          StringManager.addCategory,
          style: getBoldStyle(fontSize: FontManager.s14, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          ModulePageHeader(
            title: StringManager.itemGroupsAndCategories,
            subtitle: '${categories.length} Active Categories • Product Groups',
            bottomPadding: 14,
            onRefreshTap: () => context.showSnackBar('Refreshing item categories...'),
          ),
          Expanded(
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => AnimatedListItem(
                        index: index,
                        child: CategoryCard(category: categories[index]),
                      ),
                      childCount: categories.length,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
