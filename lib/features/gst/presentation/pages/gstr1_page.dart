import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../providers/gst_provider.dart';
import '../widgets/gstr1_context_bar.dart';
import '../widgets/gstr1_details_hub_card.dart';
import '../widgets/gstr1_quick_summary_grid.dart';
import '../widgets/gstr1_section_card.dart';
import '../widgets/gstr1_step_views.dart';

/// Manage GSTR-1 screen matching https://gstsof.com web workflow:
/// Company/GSTIN + Return Period, 4-Step Workflow Carousel, Delete All Data,
/// Frequently Used Section table, 2x2 Quick Summary, Invoice Level & Summary Level
/// Details with Autocompute Note, and Tasks & Actions.
class Gstr1Page extends ConsumerWidget {
  const Gstr1Page({super.key});

  Future<void> _confirmDeleteAll(
    BuildContext context,
    WidgetRef ref,
    Gstr1State state,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Delete all GSTR-1 data?'),
        content: Text(
          'This will clear all staged GSTR-1 data for ${state.selectedPeriod} from GSTSOF. You can re-sync anytime using Autocompute.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      ref.read(gstr1NotifierProvider.notifier).deleteAllData();
      context.showSnackBar(
        'Deleted staged GSTR-1 data for ${state.selectedPeriod}',
      );
    }
  }

  void _openSectionDetail(
    BuildContext context,
    WidgetRef ref,
    Gstr1SectionModel section,
  ) {
    Gstr1SectionDetailSheet.showSingleSection(
      context,
      section: section,
      onViewInvoices: () =>
          ref.read(gstr1NotifierProvider.notifier).setActiveStep(1),
      onAutocompute: () {
        ref.read(gstr1NotifierProvider.notifier).autocomputeData();
        context.showSnackBar(
          'Autocomputed ${section.title} from GSTSOF books',
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(gstr1NotifierProvider);
    final notifier = ref.read(gstr1NotifierProvider.notifier);
    final filteredInvoices = ref.watch(filteredGstr1InvoicesProvider);

    return Scaffold(
      backgroundColor:
          isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      body: Column(
        children: [
          ModulePageHeader(
            title: 'Manage GSTR 1',
            subtitle:
                '${state.selectedPeriod} • ${state.totalInvoices} Invoices • ${state.totalInvoiceValueFormatted}',
            bottomPadding: 14,
            secondaryActionIcon: Icons.download_rounded,
            secondaryActionTooltip: 'Download JSON',
            onSecondaryActionTap: () => context.showSnackBar(
              'Downloading GSTR-1 JSON for ${state.selectedPeriod}...',
            ),
            onRefreshTap: () async {
              await notifier.refresh();
              if (context.mounted) {
                context.showSnackBar('GSTR-1 data refreshed');
              }
            },
          ),
          Expanded(
            child: state.isBusy
                ? const ListingSkeletonView(itemCount: 4, includeSummary: true)
                : RefreshIndicator(
              color: ColorManager.dashboardGreen,
              onRefresh: () async {
                await notifier.refresh();
                if (context.mounted) {
                  context.showSnackBar('GSTR-1 synced for ${state.selectedPeriod}');
                }
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.only(top: 14, bottom: 32),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Gstr1ContextSelectors(
                      selectedCompany: state.selectedCompany,
                      selectedPeriod: state.selectedPeriod,
                      onCompanyChanged: (val) {
                        notifier.selectCompany(val);
                        context.showSnackBar('Switched GSTIN profile');
                      },
                      onPeriodChanged: (val) {
                        notifier.selectPeriod(val);
                        context.showSnackBar('Loaded GSTR-1 for $val');
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  Gstr1StepsCarousel(
                    activeStep: state.activeStep,
                    isUploadedToGstin: state.isUploadedToGstin,
                    isFiled: state.isFiled,
                    onStepSelected: (step) => notifier.setActiveStep(step),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      child: switch (state.activeStep) {
                        1 => Gstr1InvoicesStepView(
                            key: const ValueKey('step_invoices'),
                            state: state,
                            invoices: filteredInvoices,
                            onFilterChanged: notifier.setInvoiceFilter,
                            onAutocompute: () {
                              notifier.autocomputeData();
                              context.showSnackBar(
                                'Autocomputed outward invoices for ${state.selectedPeriod}',
                              );
                            },
                            onCreateInvoice: () =>
                                context.push(AppRouter.createInvoice),
                          ),
                        2 => Gstr1UploadStepView(
                            key: const ValueKey('step_upload'),
                            state: state,
                            onDownloadJson: () => context.showSnackBar(
                              'Downloading GSTR-1 JSON for ${state.selectedPeriod}...',
                            ),
                            onUpload: () async {
                              await notifier.uploadToGstin();
                              if (context.mounted) {
                                context.showSnackBar(
                                  'Uploaded ${state.totalInvoices} invoices to GSTIN Portal',
                                );
                              }
                            },
                          ),
                        3 => Gstr1FileStepView(
                            key: const ValueKey('step_file'),
                            state: state,
                            onFileReturn: () async {
                              await notifier.fileReturn();
                              if (context.mounted) {
                                context.showSnackBar(
                                  'GSTR-1 filed for ${state.selectedPeriod}!',
                                );
                              }
                            },
                          ),
                        _ => Column(
                            key: const ValueKey('step_prepare'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Gstr1QuickSummaryCard(state: state),
                              const SizedBox(height: 14),
                              Gstr1FrequentlyUsedCard(
                                sections: state.frequentSections,
                                onViewSection: (sec) =>
                                    _openSectionDetail(context, ref, sec),
                              ),
                              const SizedBox(height: 14),
                              Gstr1DetailsHubCard(
                                onViewInvoiceLevel: () {
                                  Gstr1SectionDetailSheet.showCategoryGroup(
                                    context,
                                    title: 'Invoice Level Details',
                                    sections: state.invoiceLevelSections,
                                    onSectionTap: (sec) =>
                                        _openSectionDetail(context, ref, sec),
                                  );
                                },
                                onViewSummaryLevel: () {
                                  Gstr1SectionDetailSheet.showCategoryGroup(
                                    context,
                                    title: 'Other Details (Summary Level)',
                                    sections: state.summaryLevelSections,
                                    onSectionTap: (sec) =>
                                        _openSectionDetail(context, ref, sec),
                                  );
                                },
                              ),
                              const SizedBox(height: 14),
                              Gstr1TasksActionsCard(
                                onImportTap: () {
                                  Gstr1SectionDetailSheet.showImportSheet(
                                    context,
                                    onSystemSync: () {
                                      notifier.autocomputeData();
                                      context.showSnackBar(
                                        'Synced invoices from GSTSOF books',
                                      );
                                    },
                                    onExcelImport: () {
                                      notifier.autocomputeData();
                                      context.showSnackBar(
                                        'Imported Excel/Tally data for ${state.selectedPeriod}',
                                      );
                                    },
                                  );
                                },
                                onCreateInvoiceTap: () =>
                                    context.push(AppRouter.createInvoice),
                                onDownloadJsonTap: () => context.showSnackBar(
                                  'Downloading GSTR-1 JSON (${state.totalInvoices} docs)...',
                                ),
                              ),
                              const SizedBox(height: 14),
                              Gstr1DeleteDataButton(
                                onPressed: () =>
                                    _confirmDeleteAll(context, ref, state),
                              ),
                            ],
                          ),
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
