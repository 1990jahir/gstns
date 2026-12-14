import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/eway_bill_provider.dart';
import '../widgets/eway_bill_list_workspace.dart';

/// Screen for `- EWB (Outward & Inward)` -> `Manage Eway Bills`.
class ManageEwayBillsPage extends ConsumerWidget {
  const ManageEwayBillsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(ownEwayBillsProvider);
    final notifier = ref.read(ownEwayBillsProvider.notifier);

    return EwayBillListWorkspace(state: state, notifier: notifier);
  }
}
