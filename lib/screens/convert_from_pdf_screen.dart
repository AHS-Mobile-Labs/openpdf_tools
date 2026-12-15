import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:openpdf_tools/utils/platform_file_handler.dart';
import 'package:openpdf_tools/utils/platform_helper.dart';
import 'package:openpdf_tools/utils/output_path_helper.dart';
import 'package:openpdf_tools/utils/uri_to_file.dart';
import 'package:openpdf_tools/utils/web_file_saver.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path_lib;
import 'package:openpdf_tools/config/premium_theme.dart';
import 'package:openpdf_tools/widgets/in_app_file_picker.dart';
import 'package:openpdf_tools/services/format_conversion_service.dart';
import 'package:archive/archive.dart';
import 'package:share_plus/share_plus.dart' as share_plus;
import 'pdf_viewer_screen.dart';

class ConvertFromPdfScreen extends StatefulWidget {
  const ConvertFromPdfScreen({super.key});
  @override
  State<ConvertFromPdfScreen> createState() => _ConvertFromPdfScreenState();
}

class _ConvertFromPdfScreenState extends State<ConvertFromPdfScreen> {
  bool _isProcessing = false;
  String? _selectedPdfPath;
  String? _selectedPdfName;
  Uint8List? _pdfBytes;
  String? _selectedFormat;
  static const List<ConversionFormat> conversionFormats = [
    ConversionFormat(
      name: 'PDF to Word',
      format: 'Word',
      fileExtension: 'docx',
      icon: Icons.description,
      color: Color(0xFF2E5090),
    ),
    ConversionFormat(
      name: 'PDF to PowerPoint',
      format: 'PowerPoint',
      fileExtension: 'pptx',
      icon: Icons.slideshow,
      color: Color(0xFFD24726),
    ),
    ConversionFormat(
      name: 'PDF to Excel',
      format: 'Excel',
      fileExtension: 'xlsx',
      icon: Icons.table_chart,
      color: Color(0xFF107C10),
    ),
    ConversionFormat(
      name: 'PDF to Images',
      format: 'Images',
      fileExtension: 'zip',
      icon: Icons.collections,
      color: Color(0xFF9C27B0),
    ),
    ConversionFormat(
      name: 'PDF to JPG',
      format: 'JPG',
      fileExtension: 'jpg',
      icon: Icons.image,
      color: Color(0xFFFF9800),
    ),
    ConversionFormat(
      name: 'PDF to PNG',
      format: 'PNG',
      fileExtension: 'png',
      icon: Icons.image,
      color: Color(0xFF2196F3),
    ),
    ConversionFormat(
      name: 'PDF to SVG',
      format: 'SVG',
      fileExtension: 'svg',
      icon: Icons.image,
      color: Color(0xFFFFB81C),
    ),
    ConversionFormat(
      name: 'PDF to DOCX',
      format: 'DOCX',
      fileExtension: 'docx',
      icon: Icons.file_present,
      color: Color(0xFF4472C4),
    ),
    ConversionFormat(
      name: 'PDF to PPTX',
      format: 'PPTX',
      fileExtension: 'pptx',
      icon: Icons.file_present,
      color: Color(0xFFED7D31),
    ),
    ConversionFormat(
      name: 'PDF to XLSX',
      format: 'XLSX',
      fileExtension: 'xlsx',
      icon: Icons.file_present,
      color: Color(0xFF70AD47),
    ),
    ConversionFormat(
      name: 'PDF to ODT',
      format: 'ODT',
      fileExtension: 'odt',
      icon: Icons.file_present,
      color: Color(0xFF1F497D),
    ),
    ConversionFormat(
      name: 'PDF to ODS',
      format: 'ODS',
      fileExtension: 'ods',
      icon: Icons.file_present,
      color: Color(0xFF6AA84F),
    ),
    ConversionFormat(
      name: 'PDF to ODP',
      format: 'ODP',
      fileExtension: 'odp',
      icon: Icons.file_present,
      color: Color(0xFFFF6B6B),
    ),
    ConversionFormat(
      name: 'PDF to Text',
      format: 'Text',
      fileExtension: 'txt',
      icon: Icons.description,
      color: Color(0xFF424242),
    ),
    ConversionFormat(
      name: 'PDF to RTF',
      format: 'RTF',
      fileExtension: 'rtf',
      icon: Icons.description,
      color: Color(0xFF666666),
    ),
    ConversionFormat(
      name: 'PDF to EPUB',
      format: 'EPUB',
      fileExtension: 'epub',
      icon: Icons.book,
      color: Color(0xFF8B4513),
    ),
    ConversionFormat(
      name: 'PDF to HTML',
      format: 'HTML',
      fileExtension: 'html',
      icon: Icons.code,
      color: Color(0xFFE34C26),
    ),
    ConversionFormat(
      name: 'PDF to Secure PDF',
      format: 'SecurePDF',
      fileExtension: 'pdf',
      icon: Icons.lock,
      color: Color(0xFF9C27B0),
    ),
    ConversionFormat(
      name: 'PDF to PDF/A',
      format: 'PDF/A',
      fileExtension: 'pdf',
      icon: Icons.archive,
      color: Color(0xFF1976D2),
    ),
  ];
  Future<String> _getInitialDirectory() async {
    if (kIsWeb) return '';
    try {
      final downloadsDir = await getDownloadsDirectory();
      if (downloadsDir != null && await downloadsDir.exists()) {
        return downloadsDir.path;
      }
    } catch (_) {}
    try {
      if (!kIsWeb && (PlatformHelper.isLinux || PlatformHelper.isMacOS)) {
        final homeDir = Platform.environment['HOME'];
        if (homeDir != null && await Directory(homeDir).exists()) {
          return homeDir;
        }
      }
    } catch (_) {}
    try {
      return Directory.current.path;
    } catch (_) {
      return '';
    }
  }

  bool get _hasSelectedPdf => _selectedPdfPath != null || _pdfBytes != null;
  String get _selectedDisplayName =>
      _selectedPdfName ??
      (_selectedPdfPath != null ? path_lib.basename(_selectedPdfPath!) : '');

  void _clearSelectedPdf() {
    setState(() {
      _selectedPdfPath = null;
      _selectedPdfName = null;
      _pdfBytes = null;
    });
  }

  Future<void> _pickPdf() async {
    try {
      if (kIsWeb) {
        final picked = await PlatformFileHandler.pickPlatformFile(
          allowedExtensions: ['pdf'],
        );
        if (picked != null) {
          setState(() {
            _selectedPdfPath = null;
            _selectedPdfName = picked.name;
            _pdfBytes = picked.bytes;
          });
        }
        return;
      }

      if (PlatformHelper.isAndroid) {
        final hasPermission =
            await PlatformFileHandler.requestStoragePermission();
        if (!hasPermission && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Storage permission denied. Attempting to proceed...',
              ),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (result != null && result.files.isNotEmpty) {
        final pickedPath = result.files.first.path;
        if (pickedPath == null || pickedPath.isEmpty) return;
        final realPath = await resolveToRealPath(pickedPath);
        if (!mounted) return;
        setState(() {
          _selectedPdfPath = realPath;
          _selectedPdfName = path_lib.basename(realPath);
          _pdfBytes = null;
        });
      }
    } catch (e) {
      if (!mounted) return;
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
      if (choice == 'inapp') {
        final initialDir = await _getInitialDirectory();
        if (!mounted) return;
        final selected = await showInAppFilePicker(
          context,
          initialDirectory: initialDir,
          allowedExtensions: ['pdf'],
        );
        if (selected != null) {
          setState(() {
            _selectedPdfPath = selected;
            _selectedPdfName = path_lib.basename(selected);
            _pdfBytes = null;
          });
        }
      } else if (choice == 'enter') {
        _showPathDialog();
      }
    }
  }

  void _showPathDialog() async {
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
    if (submit == true) {
      final path = controller.text.trim();
      if (path.isEmpty) return;
      final file = File(path);
      if (await file.exists()) {
        setState(() {
          _selectedPdfPath = path;
          _selectedPdfName = path_lib.basename(path);
          _pdfBytes = null;
        });
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('File not found')));
      }
    }
  }

  Future<void> _convertPdf(ConversionFormat format) async {
    if (!_hasSelectedPdf) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a PDF file first')),
      );
      return;
    }
    setState(() {
      _isProcessing = true;
      _selectedFormat = format.format;
    });
    try {
      final Uint8List pdfBytes =
          _pdfBytes ?? await File(_selectedPdfPath!).readAsBytes();
      final baseTitle = _selectedPdfName != null
          ? path_lib.basenameWithoutExtension(_selectedPdfName!)
          : (_selectedPdfPath != null
              ? path_lib.basenameWithoutExtension(_selectedPdfPath!)
              : 'document');
      final fileName = '${baseTitle}_converted.${format.fileExtension}';

      final outputBytes = await _generateConvertedBytes(
        format,
        pdfBytes,
        baseTitle,
      );
      final isPdfOutput = format.fileExtension == 'pdf';

      if (kIsWeb) {
        await WebFileSaver.saveFile(
          bytes: outputBytes,
          fileName: fileName,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Downloaded: $fileName'),
            duration: const Duration(seconds: 3),
            action: isPdfOutput
                ? SnackBarAction(
                    label: 'Open',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PdfViewerScreen(
                            externalBytes: outputBytes,
                            externalFileName: fileName,
                          ),
                        ),
                      );
                    },
                  )
                : null,
          ),
        );
        if (isPdfOutput && mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PdfViewerScreen(
                externalBytes: outputBytes,
                externalFileName: fileName,
              ),
            ),
          );
        }
        return;
      }

      final outputPath = await OutputPathHelper.createWorkingOutputPath(
        fileName: fileName,
        category: OutputCategory.exports,
      );
      final outFile = File(outputPath);
      final outDir = outFile.parent;
      if (!await outDir.exists()) await outDir.create(recursive: true);
      await outFile.writeAsBytes(outputBytes);

      if (!mounted) return;
      if (!await File(outputPath).exists()) {
        throw Exception('Conversion did not create an output file.');
      }
      final savedFile = await OutputPathHelper.exportGeneratedFile(
        sourcePath: outputPath,
        fileName: fileName,
        category: OutputCategory.exports,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved: ${savedFile.displayPath}'),
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: 'Open',
            onPressed: () {
              if (isPdfOutput) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PdfViewerScreen(
                      externalFile: File(savedFile.workingPath),
                    ),
                  ),
                );
              } else if (PlatformHelper.isMobile) {
                share_plus.SharePlus.instance.share(
                  share_plus.ShareParams(
                    files: [share_plus.XFile(savedFile.workingPath)],
                  ),
                );
              } else if (PlatformHelper.isMacOS) {
                Process.run('open', [savedFile.workingPath]);
              } else if (PlatformHelper.isWindows) {
                Process.run('explorer', [savedFile.workingPath]);
              } else if (PlatformHelper.isLinux) {
                Process.run('xdg-open', [savedFile.workingPath]);
              }
            },
          ),
        ),
      );
      if (isPdfOutput) {
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                PdfViewerScreen(externalFile: File(savedFile.workingPath)),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Conversion failed: $e')));
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<Uint8List> _generateConvertedBytes(
    ConversionFormat format,
    Uint8List pdfBytes,
    String baseTitle,
  ) async {
    switch (format.format) {
      case 'Text':
        final text = FormatConversionService.extractFullText(pdfBytes);
        return Uint8List.fromList(
          utf8.encode(text.isNotEmpty ? text : 'No text content found in PDF.'),
        );

      case 'Word':
      case 'DOCX':
        return FormatConversionService.pdfToDocx(pdfBytes);

      case 'PowerPoint':
      case 'PPTX':
        return FormatConversionService.pdfToPptx(pdfBytes);

      case 'Excel':
      case 'XLSX':
        return FormatConversionService.pdfToXlsx(pdfBytes);

      case 'ODT':
        return FormatConversionService.pdfToOdt(pdfBytes);

      case 'ODS':
        return FormatConversionService.pdfToOds(pdfBytes);

      case 'ODP':
        return FormatConversionService.pdfToOdp(pdfBytes);

      case 'HTML':
        final html = FormatConversionService.pdfToHtml(
          pdfBytes,
          title: baseTitle,
        );
        return Uint8List.fromList(utf8.encode(html));

      case 'RTF':
        final rtf = FormatConversionService.pdfToRtf(pdfBytes);
        return Uint8List.fromList(utf8.encode(rtf));

      case 'EPUB':
        return FormatConversionService.pdfToEpub(
          pdfBytes,
          title: baseTitle,
        );

      case 'SVG':
        final svg = FormatConversionService.pdfToSvg(pdfBytes);
        return Uint8List.fromList(utf8.encode(svg));

      case 'Images':
        final images = await FormatConversionService.renderPdfToImages(
          pdfBytes,
          format: 'png',
        );
        if (images.isEmpty) {
          throw Exception('No images could be extracted from PDF');
        }
        final archive = Archive();
        for (int i = 0; i < images.length; i++) {
          archive.addFile(
            ArchiveFile('page_${i + 1}.png', images[i].length, images[i]),
          );
        }
        final zipBytes = ZipEncoder().encode(archive);
        return Uint8List.fromList(zipBytes);

      case 'JPG':
      case 'PNG':
        final images = await FormatConversionService.renderPdfToImages(
          pdfBytes,
          format: format.format.toLowerCase(),
        );
        if (images.isEmpty) {
          throw Exception('No images could be generated from PDF');
        }
        return images.first;

      case 'SecurePDF':
        return FormatConversionService.encryptPdf(pdfBytes);

      case 'PDF/A':
        return FormatConversionService.createPdfA(pdfBytes);

      default:
        throw Exception('Unsupported format: ${format.format}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;
    final dividerColor = PremiumColors.divider(isDark);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final cols = width < 400
        ? 2
        : width < 640
        ? 3
        : width < 960
        ? 4
        : 5;
    final cardHeight = (118 * textScale.clamp(1.0, 1.35)).toDouble();

    return Scaffold(
      backgroundColor: PremiumColors.bg(isDark),
      appBar: AppBar(title: const Text('Export from PDF')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: PremiumSpacing.maxContentWidth,
            ),
            child: Column(
              children: [
                if (_hasSelectedPdf)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      isMobile ? 16 : 24,
                      16,
                      isMobile ? 16 : 24,
                      0,
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: PremiumColors.surface(isDark),
                        borderRadius: BorderRadius.circular(
                          PremiumSpacing.radiusLg,
                        ),
                        border: Border.all(color: dividerColor),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.picture_as_pdf_rounded,
                            color: isDark
                                ? PremiumColors.brandRedDarkMode
                                : PremiumColors.brandRed,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Selected PDF',
                                  style: PremiumTypography.labelMedium.copyWith(
                                    color: PremiumColors.textSecondary(isDark),
                                  ),
                                ),
                                Text(
                                  _selectedDisplayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: PremiumTypography.labelLarge.copyWith(
                                    color: PremiumColors.textPrimary(isDark),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: _clearSelectedPdf,
                            child: const Text('Clear'),
                          ),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: !_hasSelectedPdf
                      ? Center(
                          child: Padding(
                            padding: EdgeInsets.all(isMobile ? 16 : 24),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: PremiumSpacing.maxFormWidth,
                              ),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 40,
                                ),
                                decoration: BoxDecoration(
                                  color: PremiumColors.surface(isDark),
                                  borderRadius: BorderRadius.circular(
                                    PremiumSpacing.radiusLg,
                                  ),
                                  border: Border.all(color: dividerColor),
                                  boxShadow: PremiumShadows.subtleCard(isDark),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: PremiumColors.surfaceSecondary(
                                          isDark,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          PremiumSpacing.radiusMd,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.transform_rounded,
                                        size: 24,
                                        color: PremiumColors.textSecondary(
                                          isDark,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      'Select a PDF to export',
                                      style: PremiumTypography.headlineSmall
                                          .copyWith(
                                            color: PremiumColors.textPrimary(
                                              isDark,
                                            ),
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Convert pages into images, text, SVG, or web formats',
                                      textAlign: TextAlign.center,
                                      style: PremiumTypography.bodySmall
                                          .copyWith(
                                            color: PremiumColors.textSecondary(
                                              isDark,
                                            ),
                                          ),
                                    ),
                                    const SizedBox(height: 20),
                                    ElevatedButton.icon(
                                      onPressed: _pickPdf,
                                      icon: const Icon(
                                        Icons.folder_open_rounded,
                                        size: 17,
                                      ),
                                      label: const Text('Choose PDF'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        )
                      : GridView.builder(
                          padding: EdgeInsets.all(isMobile ? 16 : 24),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                mainAxisExtent: cardHeight,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                              ),
                          itemCount: conversionFormats.length,
                          itemBuilder: (context, index) {
                            final format = conversionFormats[index];
                            final isSelected = _selectedFormat == format.format;
                            final isProcessing = _isProcessing && isSelected;
                            return _ConversionFormatCard(
                              format: format,
                              isDark: isDark,
                              isProcessing: isProcessing,
                              isDisabled: _isProcessing && !isSelected,
                              onTap: _isProcessing
                                  ? null
                                  : () => _convertPdf(format),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ConversionFormat {
  final String name;
  final String format;
  final String fileExtension;
  final IconData icon;
  final Color color;
  const ConversionFormat({
    required this.name,
    required this.format,
    required this.fileExtension,
    required this.icon,
    required this.color,
  });
}

class _ConversionFormatCard extends StatelessWidget {
  final ConversionFormat format;
  final bool isDark;
  final bool isProcessing;
  final bool isDisabled;
  final VoidCallback? onTap;
  const _ConversionFormatCard({
    required this.format,
    required this.isDark,
    required this.isProcessing,
    required this.isDisabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dividerColor = PremiumColors.divider(isDark);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
      child: InkWell(
        onTap: isDisabled ? null : onTap,
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
            border: Border.all(color: dividerColor),
            color: PremiumColors.surface(isDark),
            boxShadow: PremiumShadows.subtleCard(isDark),
          ),
          padding: const EdgeInsets.all(12),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          PremiumSpacing.radiusSm,
                        ),
                        color: PremiumColors.surfaceSecondary(isDark),
                      ),
                      child: Icon(
                        format.icon,
                        size: 19,
                        color: isDisabled
                            ? PremiumColors.textTertiary(isDark)
                            : PremiumColors.textPrimary(isDark),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      format.name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1.25,
                        color: isDisabled
                            ? PremiumColors.textTertiary(isDark)
                            : PremiumColors.textPrimary(isDark),
                      ),
                    ),
                  ],
                ),
              ),
              if (isProcessing)
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      PremiumSpacing.radiusLg,
                    ),
                    color: Colors.black.withValues(alpha: 0.45),
                  ),
                  child: const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
