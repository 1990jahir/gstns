import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/string_manager.dart';
import '../../../../core/router/app_router.dart';
import '../providers/auth_provider.dart';

/// Executes logout cleanly and navigates to [AppRouter.login] on the very first tap,
/// even if a Drawer/BottomSheet context unmounts while awaiting the logout API response.
Future<void> performAppLogout(
  BuildContext context,
  WidgetRef ref, {
  bool closeOverlayFirst = false,
}) async {
  if (ref.read(authNotifierProvider).isLoading) return;

  // Capture router & messenger synchronously before popping overlays or awaiting I/O.
  final router = GoRouter.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);

  if (closeOverlayFirst && Navigator.of(context).canPop()) {
    Navigator.of(context).pop();
  }

  await ref.read(authNotifierProvider.notifier).logout();

  router.go(AppRouter.login);
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(
        content: Text(StringManager.loggedOutSuccessfully),
        behavior: SnackBarBehavior.floating,
        backgroundColor: ColorManager.dashboardGreenDark,
      ),
    );
}
