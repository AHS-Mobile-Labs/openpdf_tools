import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show compute, kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:openpdf_tools/config/premium_theme.dart';
import 'package:openpdf_tools/widgets/in_app_file_picker.dart';
import 'package:openpdf_tools/utils/output_path_helper.dart';
import 'package:openpdf_tools/utils/platform_helper.dart';
import 'package:openpdf_tools/utils/web_file_saver.dart';
import 'package:path/path.dart' as path_util;

Future<Uint8List> _buildPdfFromImagesIsolate(
  List<Uint8List> imageBytesList,
) async {
  final pdf = pw.Document();
  for (final bytes in imageBytesList) {
    pdf.addPage(
      pw.Page(
        build: (_) => pw.Center(child: pw.Image(pw.MemoryImage(bytes))),
      ),
    );
  }
  return Uint8List.fromList(await pdf.save());
}

class PdfFromImagesScreen extends StatefulWidget {
  const PdfFromImagesScreen({super.key});
  @override
  State<PdfFromImagesScreen> createState() => _PdfFromImagesScreenState();
}

class _PdfFromImagesScreenState extends State<PdfFromImagesScreen> {
  final List<Uint8List> _imageBytesList = [];
  final List<String> _imageNames = [];
  bool _isProcessing = false;
  Future<void> pickImages() async {
    try {
      if (kIsWeb || PlatformHelper.isMobile) {
        final picker = ImagePicker();
        final picked = await picker.pickMultiImage();
        if (picked.isNotEmpty) {
          final loadedBytes = <Uint8List>[];
          final loadedNames = <String>[];
          for (final xfile in picked) {
            loadedBytes.add(await xfile.readAsBytes());
            loadedNames.add(xfile.name);
          }
          if (!mounted) return;
          setState(() {
            _imageBytesList.addAll(loadedBytes);
            _imageNames.addAll(loadedNames);
          });
          return;
        }
        if (kIsWeb) return;
      }
      if (!mounted) return;
      final selected = await showInAppFilePickerMultiple(
        context,
        initialDirectory: Directory.current.path,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
      );
      if (!mounted) return;
      if (selected == null || selected.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('No images selected')));
        }
        return;
      }
      final loadedBytes = <Uint8List>[];
      final loadedNames = <String>[];
      for (final imgPath in selected) {
        loadedBytes.add(await File(imgPath).readAsBytes());
        loadedNames.add(path_util.basename(imgPath));
      }
      if (!mounted) return;
      setState(() {
        _imageBytesList.addAll(loadedBytes);
        _imageNames.addAll(loadedNames);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to pick images: $e')));
      }
    }
  }

  Future<void> createPdf() async {
    setState(() => _isProcessing = true);
    try {
      final processedImages = <Uint8List>[];
      for (int i = 0; i < _imageBytesList.length; i++) {
        Uint8List bytes = _imageBytesList[i];
        if (!kIsWeb) {
          try {
            bytes = await FlutterImageCompress.compressWithList(
              bytes,
              quality: 65,
            );
          } catch (_) {}
        }
        processedImages.add(bytes);
      }
      final bytes = await compute(_buildPdfFromImagesIsolate, processedImages);
      if (!mounted) return;
      final action = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('PDF Ready'),
          content: const Text(
            'Would you like to download the PDF to your device or share it with other apps?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('download'),
              child: const Text('Download'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('share'),
              child: const Text('Share'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('cancel'),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );
      if (action == 'download') {
        if (kIsWeb) {
          await WebFileSaver.saveFile(
            bytes: bytes,
            fileName: 'openpdf_images.pdf',
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Downloaded openpdf_images.pdf')),
            );
          }
        } else {
          final outputPath = await OutputPathHelper.createWorkingOutputPath(
            fileName: 'openpdf_images.pdf',
            category: OutputCategory.exports,
          );
          final file = File(outputPath);
          await file.writeAsBytes(bytes);
          final savedFile = await OutputPathHelper.exportGeneratedFile(
            sourcePath: file.path,
            fileName: 'openpdf_images.pdf',
            category: OutputCategory.exports,
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Saved to ${savedFile.displayPath}')),
            );
          }
        }
      } else if (action == 'share') {
        await Printing.sharePdf(bytes: bytes, filename: 'openpdf_images.pdf');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to create PDF: $e')));
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: const Text('PDF from Images'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_photo_alternate_outlined, size: 20),
            tooltip: 'Add images',
            onPressed: pickImages,
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: colors.chrome,
            border: Border(top: BorderSide(color: colors.divider)),
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: PremiumSpacing.maxFormWidth,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isProcessing ? null : pickImages,
                      icon: const Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 17,
                      ),
                      label: Text(
                        _imageBytesList.isEmpty ? 'Select Images' : 'Add More',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: (_imageBytesList.isEmpty || _isProcessing)
                          ? null
                          : createPdf,
                      icon: _isProcessing
                          ? SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colors.onPrimary,
                              ),
                            )
                          : const Icon(Icons.picture_as_pdf_rounded, size: 17),
                      label: Text(
                        _isProcessing
                            ? 'Creating PDF...'
                            : _imageBytesList.isEmpty
                            ? 'Create PDF'
                            : 'Create PDF (${_imageBytesList.length})',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: PremiumSpacing.maxFormWidth,
            ),
            child: _imageBytesList.isEmpty
                ? Padding(
                    padding: EdgeInsets.all(isMobile ? 16 : 24),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 40,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(
                          PremiumSpacing.radiusLg,
                        ),
                        border: Border.all(color: colors.divider),
                        boxShadow: PremiumShadows.subtleCard(colors.isDark),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: colors.surfaceSecondary,
                              borderRadius: BorderRadius.circular(
                                PremiumSpacing.radiusMd,
                              ),
                            ),
                            child: Icon(
                              Icons.photo_library_outlined,
                              size: 24,
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'No images selected',
                            style: PremiumTypography.headlineSmall.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Pick photos or scans and drag to arrange page order',
                            textAlign: TextAlign.center,
                            style: PremiumTypography.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: pickImages,
                            icon: const Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 17,
                            ),
                            label: const Text('Select Images'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ReorderableListView.builder(
                    padding: EdgeInsets.all(isMobile ? 16 : 24),
                    buildDefaultDragHandles: false,
                    itemCount: _imageBytesList.length,
                    // ignore: deprecated_member_use
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        if (newIndex > oldIndex) newIndex -= 1;
                        final itemBytes = _imageBytesList.removeAt(oldIndex);
                        _imageBytesList.insert(newIndex, itemBytes);
                        final itemName = _imageNames.removeAt(oldIndex);
                        _imageNames.insert(newIndex, itemName);
                      });
                    },
                    itemBuilder: (context, i) {
                      return Container(
                        key: ValueKey('image-$i-${_imageNames[i]}'),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(
                            PremiumSpacing.radiusMd,
                          ),
                          border: Border.all(color: colors.divider),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                PremiumSpacing.radiusXs,
                              ),
                              child: Image.memory(
                                _imageBytesList[i],
                                width: 48,
                                height: 48,
                                cacheWidth: 144,
                                filterQuality: FilterQuality.low,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _imageNames[i],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Page ${i + 1}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontFeatures: PremiumTypography.tabular,
                                      color: colors.textTertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 19,
                                color: colors.textTertiary,
                              ),
                              tooltip: 'Remove',
                              onPressed: () {
                                setState(() {
                                  _imageBytesList.removeAt(i);
                                  _imageNames.removeAt(i);
                                });
                              },
                            ),
                            ReorderableDragStartListener(
                              index: i,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                child: Icon(
                                  Icons.drag_handle_rounded,
                                  size: 20,
                                  color: colors.textTertiary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}
