import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/widgets/page_routes.dart';
import '../core/services/version_check_service.dart';
import '../core/widgets/update_dialog.dart';
import 'welcomeP.dart';
import 'homeP.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    await Future.delayed(const Duration(milliseconds: 2000));

    if (!mounted) return;

    await _checkForUpdates();

    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      Navigator.pushReplacement(
        context,
        FadePageRoute(
          page: HomePage(
            initialTabIndex: 0,
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        FadePageRoute(page: const WelcomePage()),
      );
    }
  }

  Future<void> _checkForUpdates() async {
    try {
      final versionService = VersionCheckService();
      final updateInfo = await versionService.getUpdateInfo();

      if (updateInfo != null && mounted) {
        await UpdateDialog.show(
          context: context,
          updateInfo: updateInfo,
          isMandatory: updateInfo.isMandatory,
        );

        if (updateInfo.isMandatory) {
          await Future.delayed(const Duration(seconds: 2));
          if (mounted) {
            await _checkForUpdates();
          }
        }
      }
    } catch (_) {
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/splash_bg_new.jpg',
            fit: BoxFit.cover,
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(40.0),
              child: Image.asset(
                'assets/Uppuveli-Beach-wlogo.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
