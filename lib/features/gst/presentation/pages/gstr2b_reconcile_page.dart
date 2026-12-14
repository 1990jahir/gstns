import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/gst_inward_provider.dart';
import '../widgets/gst_inward_step_views.dart';

/// Manage GSTR 2B Screen (3-step workflow: Supplier Data GSTR-2B, My Data Purchase, Match & Reconcile).
class Gstr2bReconcilePage extends ConsumerWidget {
  const Gstr2bReconcilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gstr2bProvider);
    final notifier = ref.read(gstr2bProvider.notifier);

    return Gst2a2bWorkspace(
      isGstr2b: true,
      state: state,
      notifier: notifier,
    );
  }
}
