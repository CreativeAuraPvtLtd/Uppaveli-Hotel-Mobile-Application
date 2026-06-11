import 'dart:io';

import 'package:flutter/services.dart';

/// Closes the app. On iOS uses exit(0); on Android uses SystemNavigator.pop().
/// Used by no_internet_screen "Exit App" button.
void exitApp() {
  if (Platform.isIOS) {
    exit(0);
  } else {
    SystemNavigator.pop();
  }
}
