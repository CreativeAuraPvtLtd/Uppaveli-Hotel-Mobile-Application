import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/connectivity_provider.dart';
import 'no_internet_screen.dart';

class ConnectivityWrapper extends ConsumerWidget {
  final Widget child;

  const ConnectivityWrapper({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivityAsync = ref.watch(connectivityProvider);

    return connectivityAsync.when(
      data: (isConnected) {
        if (!isConnected) {
          return const NoInternetScreen();
        }
        return child;
      },
      // Assume connected while loading to check
      loading: () => child,
      // If error (shouldn't happen often), default to child
      error: (_, __) => child,
    );
  }
}
