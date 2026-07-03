import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/localization/app_strings.dart';

class CameraFilterChoiceScreen extends StatelessWidget {
  const CameraFilterChoiceScreen({super.key});

  static const MethodChannel _glassesArChannel = MethodChannel(
    'beauty_studio/glasses_ar',
  );

  Future<void> _openGlasses(BuildContext context) async {
    if (!Platform.isIOS) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Camera try-on is available only on iPhone.'),
        ),
      );
      return;
    }

    try {
      await _glassesArChannel.invokeMethod<void>('open');
    } on PlatformException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? error.code)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(strings.chooseFilter)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            FilledButton(
              onPressed: () => _openGlasses(context),
              child: Text(strings.glasses),
            ),
          ],
        ),
      ),
    );
  }
}
