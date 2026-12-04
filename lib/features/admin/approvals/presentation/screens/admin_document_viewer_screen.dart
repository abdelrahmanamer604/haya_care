import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/local_image_helper.dart';
import 'package:haya_care/core/widgets/app_loading_indicator.dart';
import 'package:haya_care/l10n/app_localizations.dart';
import 'package:printing/printing.dart';

class AdminDocumentViewerScreen extends StatelessWidget {
  final String title;
  final String filePath;

  const AdminDocumentViewerScreen({
    super.key,
    required this.title,
    required this.filePath,
  });

  bool get _isPdf =>
      filePath.startsWith('data:application/pdf') ||
      filePath.toLowerCase().endsWith('.pdf');

  bool get _isImage =>
      filePath.startsWith('data:image/') ||
      filePath.toLowerCase().endsWith('.jpg') ||
      filePath.toLowerCase().endsWith('.jpeg') ||
      filePath.toLowerCase().endsWith('.png');

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: colors.cardBackground,
        elevation: 0,
        title: Text(
          title,
          style: context.textTheme.titleMedium?.copyWith(
            color: colors.brandNavy,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _isImage
          ? InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: buildLocalImageWidget(filePath, fit: BoxFit.contain),
                ),
              ),
            )
          : _isPdf
              ? FutureBuilder<Uint8List?>(
                  future: readLocalFileBytes(filePath),
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const AppLoadingIndicator();
                    }
                    final bytes = snap.data;
                    if (bytes == null || bytes.isEmpty) {
                      return Center(child: Text(s.adminNotUploaded));
                    }
                    return PdfPreview(
                      build: (_) async => bytes,
                      allowPrinting: false,
                      allowSharing: true,
                      canChangeOrientation: false,
                      canChangePageFormat: false,
                      canDebug: false,
                    );
                  },
                )
              : Center(child: Text(s.adminNotUploaded)),
    );
  }
}
