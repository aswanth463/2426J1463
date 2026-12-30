import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Safe error boundary for uncaught framework errors.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };

  // Safe error boundary for uncaught async platform/isolate errors.
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Handled async error: $error');
    return true;
  };

  // Safe fallback UI for widget build errors.
  ErrorWidget.builder = (details) => const Material(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Something went wrong displaying this section. Please go back and try again.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );

  runApp(const FileviaApp());
}
