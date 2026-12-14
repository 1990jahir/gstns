import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/gst_inward_provider.dart';
import '../widgets/gst_inward_step_views.dart';

/// Manage GSTR 2A Screen (3-step workflow: Supplier Data GSTR-2A, My Data Purchase, Match & Reconcile).
class Gstr2aPage extends ConsumerWidget {
  const Gstr2aPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gstr2aProvider);
    final notifier = ref.read(gstr2aProvider.notifier);

    return Gst2a2bWorkspace(
      isGstr2b: false,
      state: state,
      notifier: notifier,
    );
  }
}
