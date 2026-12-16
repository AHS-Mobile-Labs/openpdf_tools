import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart' show compute, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:openpdf_tools/config/premium_theme.dart';
import 'package:openpdf_tools/widgets/in_app_file_picker.dart';
import 'package:openpdf_tools/utils/platform_file_handler.dart';
import 'package:openpdf_tools/utils/platform_helper.dart';
import 'package:openpdf_tools/utils/output_path_helper.dart';
import 'package:openpdf_tools/utils/web_file_saver.dart';
import 'package:path/path.dart' as p;
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'pdf_viewer_screen.dart';

Future<Uint8List> _compressPdfBytesIsolate(Uint8List inputBytes) async {
  final document = PdfDocument(inputBytes: inputBytes);
  try {
    document.compressionLevel = PdfCompressionLevel.best;
    document.fileStructure.crossReferenceType =
        PdfCrossReferenceType.crossReferenceStream;
    document.fileStructure.incrementalUpdate = false;
    final savedBytes = await document.save();
    return Uint8List.fromList(savedBytes);
  } finally {
    document.dispose();
  }
}

Future<void> _compressPdfFileIsolate(Map<String, String> args) async {
  final inputPath = args['inputPath']!;
  final outputPath = args['outputPath']!;
  final inputBytes = await File(inputPath).readAsBytes();
  final savedBytes = await _compressPdfBytesIsolate(inputBytes);
  final outputFile = File(outputPath);
  if (!await outputFile.parent.exists()) {
    await outputFile.parent.create(recursive: true);
  }
  await outputFile.writeAsBytes(savedBytes, flush: true);
}

class CompressPdfScreen extends StatefulWidget {
  const CompressPdfScreen({super.key});
  @override
  State<CompressPdfScreen> createState() => _CompressPdfScreenState();
}

class _CompressPdfScreenState extends State<CompressPdfScreen> {
  static const platform = MethodChannel('com.openpdf.tools/pdfManipulation');
  String? _pdfPath;
  String? _pdfName;
  Uint8List? _pdfBytes;
  int? _pdfSize;
  bool _isProcessing = false;
  int _quality = 60;
  Future<void> pickPdf() async {
    try {
      if (PlatformHelper.isAndroid) {
        await PlatformFileHandler.requestFilePermissions();
      }
      final picked = await PlatformFileHandler.pickPlatformFile(
        dialogTitle: 'Select PDF to compress',
      );
      if (!mounted || picked == null) return;
      setState(() {
        _pdfPath = picked.path ?? picked.name;
        _pdfName = picked.name;
        _pdfBytes = picked.bytes;
        _pdfSize = picked.size;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Selected: ${picked.name}',
            style: TextStyle(color: context.appColors.onSuccess),
          ),
          backgroundColor: context.appColors.success,
        ),
      );
    } catch (e) {
      final choice = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('File picker failed'),
          content: Text('File picker failed: $e\n\nChoose an option:'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('inapp'),
              child: const Text('Use in-app picker'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('enter'),
              child: const Text('Enter path'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('cancel'),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (choice == 'inapp') {
        final selected = await showInAppFilePicker(
          context,
          initialDirectory: Directory.current.path,
          allowedExtensions: ['pdf'],
        );
        if (!mounted) return;
        if (selected != null) {
          setState(() => _pdfPath = selected);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Selected: $selected')));
        }
      } else if (choice == 'enter') {
        final controller = TextEditingController();
        final submit = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Enter PDF path'),
            content: TextField(
              controller: controller,
              decoration: const InputDecoration(hintText: '/path/to/file.pdf'),
              keyboardType: TextInputType.text,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        if (!mounted) return;
        if (submit == true) {
          final path = controller.text.trim();
          if (path.isEmpty) return;
          final file = File(path);
          if (await file.exists()) {
            if (!mounted) return;
            setState(() => _pdfPath = path);
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Selected: $path')));
          } else {
            if (!mounted) return;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('File not found')));
          }
        }
      }
    }
  }

  Future<Uint8List> _compressPdfBytes(Uint8List inputBytes, int quality) {
    return compute(_compressPdfBytesIsolate, inputBytes);
  }

  Future<void> compressPdf() async {
    if (_pdfPath == null && _pdfBytes == null) return;
    if (kIsWeb) {
      if (_pdfBytes == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a PDF file first')),
        );
        return;
      }
      setState(() => _isProcessing = true);
      try {
        final compressedBytes = await _compressPdfBytes(_pdfBytes!, _quality);
        final outName = 'compressed_${_pdfName ?? "document.pdf"}';
        await WebFileSaver.saveFile(bytes: compressedBytes, fileName: outName);
        final originalSize = _pdfBytes!.length;
        final compressedSize = compressedBytes.length;
        final reduction = ((1 - compressedSize / originalSize) * 100).toStringAsFixed(1);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Compressed: ${(compressedSize / 1024).toStringAsFixed(2)} KB (reduced by $reduction%). Downloaded to browser!',
                style: TextStyle(color: context.appColors.onSuccess),
              ),
              backgroundColor: context.appColors.success,
            ),
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PdfViewerScreen(
                externalBytes: compressedBytes,
                externalFileName: outName,
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Compression failed: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isProcessing = false);
      }
      return;
    }
    setState(() => _isProcessing = true);
    try {
      final outputPath = await OutputPathHelper.createWorkingOutputPath(
        fileName: OutputPathHelper.outputFileName(
          sourcePath: _pdfPath!,
          suffix: 'compressed',
          extension: 'pdf',
        ),
        category: OutputCategory.exports,
      );
      debugPrint('[CompressPdf] Compressing PDF from: $_pdfPath');
      debugPrint('[CompressPdf] Output path: $outputPath');
      debugPrint('[CompressPdf] Platform: ${PlatformHelper.platformName}');
      if (PlatformHelper.isAndroid) {
        try {
          await _compressPdfAndroid(outputPath);
        } catch (e) {
          debugPrint(
            '[CompressPdf] Android native compression failed, falling back to Dart: $e',
          );
          await _compressPdfDart(_pdfPath!, outputPath, _quality);
        }
      } else if (PlatformHelper.isDesktop) {
        try {
          await _compressPdfDesktop(outputPath);
        } catch (e) {
          debugPrint(
            '[CompressPdf] Desktop GS compression failed, falling back to Dart: $e',
          );
          await _compressPdfDart(_pdfPath!, outputPath, _quality);
        }
      } else {
        await _compressPdfDart(_pdfPath!, outputPath, _quality);
      }
      final compressedFile = File(outputPath);
      if (!await compressedFile.exists()) {
        throw Exception('Compressed PDF was not created at: $outputPath');
      }
      final savedFile = await OutputPathHelper.exportGeneratedFile(
        sourcePath: outputPath,
        fileName: p.basename(outputPath),
        category: OutputCategory.exports,
      );
      final originalSize = await File(_pdfPath!).length();
      final compressedSize = await compressedFile.length();
      final reduction = ((1 - compressedSize / originalSize) * 100)
          .toStringAsFixed(1);
      debugPrint(
        '[CompressPdf] Success! Original: ${(originalSize / 1024).toStringAsFixed(2)} KB, Compressed: ${(compressedSize / 1024).toStringAsFixed(2)} KB',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Compressed: ${(compressedSize / 1024).toStringAsFixed(2)} KB (reduced by $reduction%). Saved to ${savedFile.displayPath}',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                PdfViewerScreen(externalFile: File(savedFile.workingPath)),
          ),
        );
      }
    } on TimeoutException {
      debugPrint('[CompressPdf] Compression timed out');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File too large or complex. Try a smaller file.'),
          ),
        );
      }
    } catch (e) {
      debugPrint('[CompressPdf] Error: $e');
      if (mounted) {
        String errorMsg = 'Compression failed';
        if (e.toString().contains('No such file')) {
          errorMsg = 'Output directory not accessible. Please try again.';
        } else if (e.toString().contains('Ghostscript')) {
          errorMsg =
              'Ghostscript not installed. Saved as copy without compression.';
        } else {
          errorMsg = 'Compression failed: $e';
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMsg)));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _compressPdfAndroid(String outputPath) async {
    // Ensure output directory exists
    final dir = File(outputPath).parent;
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    try {
      final result = await platform
          .invokeMethod<String>('compressPdf', {
            'inputPath': _pdfPath!,
            'outputPath': outputPath,
            'quality': _quality,
          })
          .timeout(
            const Duration(seconds: 180), // increase for large files
            onTimeout: () => throw TimeoutException('Compression timed out'),
          );

      if (result == null || result.isEmpty) {
        throw Exception('Compression returned empty path');
      }
      debugPrint('[CompressPdf] Android compression successful: $result');
    } on PlatformException catch (e) {
      throw Exception('Compression failed: ${e.message}\n${e.details}');
    }
  }

  Future<void> _compressPdfDesktop(String outputPath) async {
    try {
      final targetDpi = (72 + (_quality * 1.5)).round().clamp(72, 300);
      final pdfSettings = _quality < 40
          ? '/screen'
          : (_quality < 75 ? '/ebook' : '/printer');
      final result = await Process.run('gs', [
        '-sDEVICE=pdfwrite',
        '-dCompatibilityLevel=1.4',
        '-dPDFSETTINGS=$pdfSettings',
        '-dNOPAUSE',
        '-dQUIET',
        '-dBATCH',
        '-dDetectDuplicateImages',
        '-dCompressFonts=true',
        '-r$targetDpi',
        '-dDownsampleColorImages=true',
        '-dColorImageDownsampleType=/Bicubic',
        '-dColorImageResolution=$targetDpi',
        '-dGrayImageDownsampleType=/Bicubic',
        '-dGrayImageResolution=$targetDpi',
        '-dMonoImageDownsampleType=/Bicubic',
        '-dMonoImageResolution=$targetDpi',
        '-sOutputFile=$outputPath',
        _pdfPath!,
      ]);
      debugPrint('[CompressPdf] Ghostscript exit code: ${result.exitCode}');
      if (result.exitCode != 0) {
        debugPrint('[CompressPdf] Ghostscript error: ${result.stderr}');
        throw Exception('Ghostscript compression failed: ${result.stderr}');
      }
    } catch (e) {
      if (e.toString().contains('No such file or directory')) {
        throw Exception(
          'Ghostscript is not installed. Install ghostscript to compress PDFs on desktop.',
        );
      }
      rethrow;
    }
  }

  Future<void> _compressPdfDart(
    String inputPath,
    String outputPath,
    int quality,
  ) {
    return compute(_compressPdfFileIsolate, <String, String>{
      'inputPath': inputPath,
      'outputPath': outputPath,
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(title: const Text('Compress PDF')),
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
                      onPressed: _isProcessing ? null : pickPdf,
                      icon: const Icon(Icons.folder_open_rounded, size: 17),
                      label: Text(_pdfPath == null ? 'Select PDF' : 'Change'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: (_pdfPath == null || _isProcessing)
                          ? null
                          : compressPdf,
                      icon: _isProcessing
                          ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colors.onPrimary,
                              ),
                            )
                          : const Icon(Icons.compress_rounded, size: 17),
                      label: Text(
                        _isProcessing ? 'Compressing...' : 'Compress PDF',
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
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: PremiumSpacing.maxFormWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Compress PDF',
                    style: PremiumTypography.headlineLarge.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Reduce file size locally while choosing the output quality level.',
                    style: PremiumTypography.bodyMedium.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(
                        PremiumSpacing.radiusLg,
                      ),
                      border: Border.all(color: colors.divider),
                      boxShadow: PremiumShadows.subtleCard(colors.isDark),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colors.accentSoft,
                            borderRadius: BorderRadius.circular(
                              PremiumSpacing.radiusMd,
                            ),
                          ),
                          child: Icon(
                            _pdfPath == null
                                ? Icons.upload_file_rounded
                                : Icons.picture_as_pdf_rounded,
                            color: colors.accent,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _pdfPath != null
                                    ? (_pdfName ?? p.basename(_pdfPath!))
                                    : 'No PDF selected',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PremiumTypography.labelLarge.copyWith(
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _pdfPath != null && _pdfSize != null
                                    ? '${(_pdfSize! / 1024).toStringAsFixed(1)} KB'
                                    : 'Choose a PDF file to optimize',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontFeatures: PremiumTypography.tabular,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_pdfPath != null)
                          IconButton(
                            onPressed: _isProcessing
                                ? null
                                : () => setState(() {
                                    _pdfPath = null;
                                    _pdfName = null;
                                    _pdfBytes = null;
                                    _pdfSize = null;
                                  }),
                            icon: const Icon(Icons.close_rounded, size: 18),
                            tooltip: 'Clear',
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(
                        PremiumSpacing.radiusLg,
                      ),
                      border: Border.all(color: colors.divider),
                      boxShadow: PremiumShadows.subtleCard(colors.isDark),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Compression Level',
                              style: PremiumTypography.labelLarge.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                            Text(
                              _getQualityLabel(_quality),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                fontFeatures: PremiumTypography.tabular,
                                color: colors.accent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: colors.surfaceSecondary,
                            borderRadius: BorderRadius.circular(
                              PremiumSpacing.radiusMd,
                            ),
                          ),
                          child: Row(
                            children: [
                              _buildPresetOption(
                                label: 'Screen',
                                selected: _quality <= 40,
                                colors: colors,
                                onTap: () => setState(() => _quality = 30),
                              ),
                              _buildPresetOption(
                                label: 'eBook',
                                selected: _quality > 40 && _quality <= 65,
                                colors: colors,
                                onTap: () => setState(() => _quality = 60),
                              ),
                              _buildPresetOption(
                                label: 'Print',
                                selected: _quality > 65,
                                colors: colors,
                                onTap: () => setState(() => _quality = 85),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Slider(
                          value: _quality.toDouble(),
                          min: 20,
                          max: 90,
                          divisions: 7,
                          activeColor: colors.primary,
                          label: _getQualityLabel(_quality),
                          onChanged: (v) =>
                              setState(() => _quality = v.toInt()),
                        ),
                        Text(
                          _getQualityDescription(_quality),
                          style: PremiumTypography.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_isProcessing) ...[
                    const SizedBox(height: 16),
                    const LinearProgressIndicator(),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Compressing PDF...',
                        style: PremiumTypography.bodySmall.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPresetOption({
    required String label,
    required bool selected,
    required AppColorTheme colors,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
          child: AnimatedContainer(
            duration: PremiumMotion.quick,
            curve: PremiumMotion.curve,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: selected ? colors.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
              border: selected ? Border.all(color: colors.divider) : null,
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? colors.textPrimary : colors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _getQualityLabel(int quality) {
    if (quality <= 40) return 'Screen (Low)';
    if (quality <= 65) return 'eBook (Balanced)';
    return 'Print (High)';
  }

  String _getQualityDescription(int quality) {
    if (quality <= 40) {
      return 'Smallest file size, suited for fast sharing and on-screen reading.';
    } else if (quality <= 65) {
      return 'Balanced compression for readable text and crisp graphics.';
    }
    return 'Highest visual quality with moderate file size reduction.';
  }
}
