import 'dart:io';

import 'package:material_ui/material_ui.dart';

/// Full-screen, pinch-zoomable viewer for task image attachments.
///
/// Images are rendered in-app instead of being handed to the external
/// platform viewer (OpenFilex), which on some Android 11 devices shows a
/// black screen with only a Share option for files under the app's
/// private storage directory.
class FullScreenImageViewer extends StatelessWidget {
  const FullScreenImageViewer({
    super.key,
    required this.imageFile,
    required this.fileName,
  });

  final File imageFile;
  final String fileName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(fileName),
      ),
      body: Center(
        child: InteractiveViewer(
          maxScale: 5,
          child: Image.file(
            imageFile,
            key: const Key('task-attachment-fullscreen-image'),
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'This image could not be displayed.',
                style: TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
