import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:openpdf_tools/config/premium_theme.dart';
import 'package:openpdf_tools/utils/platform_file_handler.dart';
import 'package:openpdf_tools/utils/output_path_helper.dart';
import 'package:openpdf_tools/utils/web_file_saver.dart';
import 'package:path/path.dart' as p;
import '../services/pdf_manipulation_service.dart';
import 'pdf_viewer_screen.dart';

class SplitPdfScreen extends StatefulWidget {
  const SplitPdfScreen({super.key});
  @override
  State<SplitPdfScreen> createState() => _SplitPdfScreenState();
}

class _SplitPdfScreenState extends State<SplitPdfScreen> {
  String? _pdfPath;
  String? _pdfName;
  Uint8List? _pdfBytes;
  int? _pdfSizeInBytes;
  int? _pageCount;
  bool _isProcessing = false;
  String? _errorMessage;
  bool _extractAllPages = true;
  late TextEditingController _startPageController;
  late TextEditingController _endPageController;
  @override
  void initState() {
    super.initState();
    _startPageController = TextEditingController();
    _endPageController = TextEditingController();
  }

  @override
  void dispose() {
    _startPageController.dispose();
    _endPageController.dispose();
    super.dispose();
  }

  Future<void> _pickPdf() async {
    try {
      final picked = await PlatformFileHandler.pickPlatformFile(
        dialogTitle: 'Choose a PDF to split',
      );
      if (!mounted || picked == null) return;
      int pageCount = 0;
      if (kIsWeb) {
        if (picked.bytes == null) return;
        pageCount = await PdfManipulationService.getPageCountFromBytesAsync(
          picked.bytes!,
        );
      } else if (picked.path != null) {
        pageCount = await PdfManipulationService.getPageCount(picked.path!);
      }
      if (!mounted) return;
      if (pageCount <= 0) {
        setState(() {
          _errorMessage =
              'Could not read the PDF page count. Try another file.';
        });
        return;
      }
      setState(() {
        _pdfPath = picked.path ?? picked.name;
        _pdfName = picked.name;
        _pdfBytes = picked.bytes;
        _pdfSizeInBytes = picked.size;
        _pageCount = pageCount;
        _errorMessage = null;
        _startPageController.text = '1';
        _endPageController.text = pageCount.toString();
      });
      final colors = context.appColors;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Selected: ${picked.name}',
            style: TextStyle(color: colors.onSuccess),
          ),
          backgroundColor: colors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Error picking file: $e');
    }
  }

  Future<void> _splitPdf() async {
    if (_pdfPath == null && _pdfBytes == null) {
      setState(() => _errorMessage = 'Please select a PDF file');
      return;
    }
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });
    try {
      if (kIsWeb) {
        if (_pdfBytes == null) {
          setState(() {
            _isProcessing = false;
            _errorMessage = 'No PDF data found. Please select file again.';
          });
          return;
        }
        final baseName = (_pdfName ?? 'document').replaceAll(
          RegExp(r'\.pdf$', caseSensitive: false),
          '',
        );
        final savedFiles = <ExportedFile>[];
        final webBytesList = <Uint8List>[];

        if (_extractAllPages) {
          final pagesBytes = await PdfManipulationService.splitPdfBytes(
            _pdfBytes!,
          );
          for (var i = 0; i < pagesBytes.length; i++) {
            final outName = '${baseName}_page_${i + 1}.pdf';
            await WebFileSaver.saveFile(bytes: pagesBytes[i], fileName: outName);
            savedFiles.add(
              ExportedFile(
                workingPath: outName,
                displayPath: outName,
                fileName: outName,
                isUserVisible: true,
              ),
            );
            webBytesList.add(pagesBytes[i]);
          }
        } else {
          final startPage = int.tryParse(_startPageController.text.trim());
          final endPage = int.tryParse(_endPageController.text.trim());
          if (startPage == null ||
              endPage == null ||
              startPage < 1 ||
              endPage < startPage) {
            setState(() {
              _isProcessing = false;
              _errorMessage =
                  'Invalid page range. Start must be >= 1 and <= End';
            });
            return;
          }
          if (_pageCount != null && endPage > _pageCount!) {
            setState(() {
              _isProcessing = false;
              _errorMessage = 'End page must be ${_pageCount!} or less';
            });
            return;
          }
          final rangeBytes = await PdfManipulationService.splitPdfRangeBytes(
            _pdfBytes!,
            startPage: startPage,
            endPage: endPage,
          );
          final outName = '${baseName}_pages_${startPage}_$endPage.pdf';
          await WebFileSaver.saveFile(bytes: rangeBytes, fileName: outName);
          savedFiles.add(
            ExportedFile(
              workingPath: outName,
              displayPath: outName,
              fileName: outName,
              isUserVisible: true,
            ),
          );
          webBytesList.add(rangeBytes);
        }
        if (!mounted) return;
        setState(() => _isProcessing = false);
        _showSuccessDialog(savedFiles, webBytesList: webBytesList);
        return;
      }

      late List<String> outputPaths;
      if (_extractAllPages) {
        outputPaths = await PdfManipulationService.splitPdf(_pdfPath!);
      } else {
        final startPage = int.tryParse(_startPageController.text.trim());
        final endPage = int.tryParse(_endPageController.text.trim());
        if (startPage == null || endPage == null) {
          setState(() {
            _isProcessing = false;
            _errorMessage = 'Please enter valid page numbers';
          });
          return;
        }
        if (startPage < 1 || endPage < startPage) {
          setState(() {
            _isProcessing = false;
            _errorMessage = 'Invalid page range. Start must be >= 1 and <= End';
          });
          return;
        }
        if (_pageCount != null && endPage > _pageCount!) {
          setState(() {
            _isProcessing = false;
            _errorMessage = 'End page must be ${_pageCount!} or less';
          });
          return;
        }
        final outputPath = await PdfManipulationService.splitPdfRange(
          _pdfPath!,
          startPage: startPage,
          endPage: endPage,
        );
        outputPaths = [outputPath];
      }
      final savedFiles = <ExportedFile>[];
      for (final outputPath in outputPaths) {
        savedFiles.add(
          await OutputPathHelper.exportGeneratedFile(
            sourcePath: outputPath,
            fileName: p.basename(outputPath),
            category: OutputCategory.exports,
          ),
        );
      }
      int totalBytes = 0;
      for (final f in savedFiles) {
        try {
          final file = File(f.workingPath);
          if (await file.exists()) {
            totalBytes += await file.length();
          }
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() => _isProcessing = false);
      _showSuccessDialog(savedFiles, totalFileBytes: totalBytes);
    } catch (e) {
      if (!mounted) return;
      String errorMessage = 'Failed to split PDF: $e';
      if (e.toString().contains('MissingPluginException')) {
        errorMessage =
            'PDF split feature not available on this device. Please try a different method or update the app.';
      } else if (e.toString().contains('Permission denied')) {
        errorMessage =
            'Permission denied: Unable to access PDF files. Please check storage permissions.';
      } else if (e.toString().contains('File not found')) {
        errorMessage =
            'The PDF file could not be accessed. Please select the file again.';
      }
      setState(() {
        _isProcessing = false;
        _errorMessage = errorMessage;
      });
      final colors = context.appColors;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errorMessage,
            style: TextStyle(color: colors.onError),
          ),
          backgroundColor: colors.error,
        ),
      );
    }
  }

  void _clearSelection() {
    setState(() {
      _pdfPath = null;
      _pdfName = null;
      _pdfBytes = null;
      _pdfSizeInBytes = null;
      _pageCount = null;
      _errorMessage = null;
      _startPageController.clear();
      _endPageController.clear();
      _extractAllPages = true;
    });
  }

  void _showSuccessDialog(
    List<ExportedFile> savedFiles, {
    List<Uint8List>? webBytesList,
    int? totalFileBytes,
  }) {
    final firstFile = savedFiles.first;
    final colors = context.appColors;
    int totalBytes = totalFileBytes ?? 0;
    if (webBytesList != null) {
      for (final b in webBytesList) {
        totalBytes += b.length;
      }
    }
    final sizeDisplay = totalBytes > 0
        ? PlatformFileHandler.getHumanReadableFileSize(totalBytes)
        : _sizeDisplay(_pdfSizeInBytes);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Split Complete'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle, color: colors.success, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Created ${savedFiles.length} PDF file(s)',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.infoSoft,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: colors.info.withValues(alpha: 0.25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Output Size: $sizeDisplay',
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    kIsWeb ? 'Downloaded to browser' : 'Saved to: ${firstFile.displayPath}',
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              if (kIsWeb) {
                if (webBytesList != null && webBytesList.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PdfViewerScreen(
                        externalBytes: webBytesList.first,
                        externalFileName: firstFile.fileName,
                      ),
                    ),
                  );
                }
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PdfViewerScreen(
                      externalFile: File(firstFile.workingPath),
                    ),
                  ),
                );
              }
            },
            icon: const Icon(Icons.visibility),
            label: const Text('View First'),
          ),
        ],
      ),
    );
  }

  String _sizeDisplay(int? bytes) {
    if (bytes == null) return 'Unknown size';
    return PlatformFileHandler.getHumanReadableFileSize(bytes);
  }

  Widget _buildErrorBanner(AppColorTheme colors) {
    if (_errorMessage == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.errorSoft,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.error.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: colors.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _errorMessage!,
              style: PremiumTypography.bodySmall.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileCard(AppColorTheme colors) {
    final hasFile = _pdfPath != null;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: colors.accentSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              hasFile ? Icons.picture_as_pdf : Icons.upload_file,
              color: colors.accent,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasFile ? _pdfName! : 'No PDF selected',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PremiumTypography.labelLarge.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hasFile
                      ? '${_pageCount ?? 0} ${_pageCount == 1 ? 'page' : 'pages'} • ${_sizeDisplay(_pdfSizeInBytes)}'
                      : 'Choose one PDF, then split all pages or a page range.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: PremiumTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (hasFile)
            IconButton(
              onPressed: _isProcessing ? null : _clearSelection,
              icon: const Icon(Icons.close),
              tooltip: 'Clear',
            ),
        ],
      ),
    );
  }

  Widget _buildModeCard({
    required AppColorTheme colors,
    required bool selected,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: _isProcessing ? null : onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? colors.accentSoft : colors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? colors.accent : colors.divider,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: colors.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: PremiumTypography.labelLarge.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: PremiumTypography.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: selected ? colors.accent : colors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(AppColorTheme colors) {
    final canSplit = !_isProcessing && _pdfPath != null;
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: BoxDecoration(
          color: colors.chrome,
          border: Border(
            top: BorderSide(color: colors.divider),
          ),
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
                    onPressed: _isProcessing ? null : _pickPdf,
                    icon: const Icon(Icons.upload_file, size: 17),
                    label: Text(_pdfPath == null ? 'Select PDF' : 'Change'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: canSplit ? _splitPdf : null,
                    icon: _isProcessing
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(
                                colors.onPrimary,
                              ),
                            ),
                          )
                        : const Icon(Icons.call_split, size: 17),
                    label: Text(_isProcessing ? 'Splitting...' : 'Split PDF'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: const Text('Split PDF'),
        elevation: 0,
      ),
      bottomNavigationBar: _buildBottomBar(colors),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          isMobile ? 16 : 24,
          16,
          isMobile ? 16 : 24,
          24,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Split PDF',
                  style: PremiumTypography.headlineLarge.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Extract every page into separate PDFs, or keep one page range as a new PDF.',
                  style: PremiumTypography.bodyMedium.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                _buildFileCard(colors),
                _buildErrorBanner(colors),
                if (_isProcessing) ...[
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(),
                ],
                const SizedBox(height: 22),
                Text(
                  'Split Mode',
                  style: PremiumTypography.headlineSmall.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                _buildModeCard(
                  colors: colors,
                  selected: _extractAllPages,
                  icon: Icons.dashboard_outlined,
                  title: 'All Pages',
                  subtitle: _pageCount == null
                      ? 'Create one PDF per page.'
                      : 'Create ${_pageCount!} separate PDF file(s).',
                  onTap: () => setState(() => _extractAllPages = true),
                ),
                const SizedBox(height: 10),
                _buildModeCard(
                  colors: colors,
                  selected: !_extractAllPages,
                  icon: Icons.view_agenda_outlined,
                  title: 'Page Range',
                  subtitle: 'Create one PDF from a selected range.',
                  onTap: () => setState(() => _extractAllPages = false),
                ),
                  if (!_extractAllPages) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _startPageController,
                            decoration: InputDecoration(
                              labelText: 'Start Page',
                              helperText: _pageCount == null
                                  ? null
                                  : '1-${_pageCount!}',
                              border: const OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _endPageController,
                            decoration: InputDecoration(
                              labelText: 'End Page',
                              helperText: _pageCount == null
                                  ? null
                                  : '1-${_pageCount!}',
                              border: const OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
  }
}
