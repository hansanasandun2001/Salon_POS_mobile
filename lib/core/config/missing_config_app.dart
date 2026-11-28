import 'package:flutter/material.dart';

/// Developer-only screen shown when the app was started without
/// `--dart-define=API_BASE_URL=...`. English on purpose: users never see it,
/// release builds are always built with the URL.
class MissingConfigApp extends StatelessWidget {
  const MissingConfigApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'API_BASE_URL is missing',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 16),
                Text('Start the app with:'),
                SizedBox(height: 8),
                SelectableText(
                  'flutter run --dart-define=API_BASE_URL=https://<backend-host>',
                  style: TextStyle(fontFamily: 'monospace'),
                ),
                SizedBox(height: 16),
                Text('Or press Run in VS Code ("Salora POS (dev)").'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
