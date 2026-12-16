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
import 'package:share_plus/share_plus.dart' show XFile;
import 'package:share_plus/share_plus.dart' as share_plus;
import '../services/pdf_repair_service.dart';
import '../config/premium_theme.dart';
import 'pdf_viewer_screen.dart';

class RepairPdfScreen extends StatefulWidget {
  const RepairPdfScreen({super.key});
  @override
  State<RepairPdfScreen> createState() => _RepairPdfScreenState();
}

class _RepairPdfScreenState extends State<RepairPdfScreen> {
  String? _selectedFilePath;
  String? _fileName;
  Uint8List? _fileBytes;
  bool _isProcessing = false;
  bool _isAnalyzing = false;
  Map<String, dynamic>? _analysisResult;
  PDFIntegrityReport? _integrityReport;
  String _processingStatus = '';

  bool get _hasSelectedFile => _selectedFilePath != null || _fileBytes != null;
  @override
  void dispose() {
    debugPrint('[RepairPdfScreen] Disposing screen');
    super.dispose();
  }

  void _safeSetState(VoidCallback callback) {
    if (mounted) {
      setState(callback);
    }
  }

  Future<void> _pickPDFFile() async {
    try {
      if (kIsWeb) {
        final picked = await PlatformFileHandler.pickPlatformFile(
          allowedExtensions: ['pdf'],
        );
        if (picked != null) {
          _safeSetState(() {
            _selectedFilePath = null;
            _fileName = picked.name;
            _fileBytes = picked.bytes;
            _analysisResult = null;
            _integrityReport = null;
          });
        }
        return;
      }

      if (PlatformHelper.isAndroid) {
        final hasPermission =
            await PlatformFileHandler.requestStoragePermission();
        if (!hasPermission && mounted) {
          _showErrorSnackBar(
            'Storage permission denied. Attempting to proceed...',
          );
        }
      }
      debugPrint('[RepairPdfScreen] Opening file picker');
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: false,
      );
      if (result != null && result.files.isNotEmpty) {
        final filePath = result.files.first.path;
        final fileName = result.files.first.name;
        if (filePath == null || filePath.isEmpty) return;
        final realPath = await resolveToRealPath(filePath);
        if (!mounted) return;
        debugPrint('[RepairPdfScreen] File selected: $fileName at $filePath');
        _safeSetState(() {
          _selectedFilePath = realPath;
          _fileName = fileName;
          _fileBytes = null;
          _analysisResult = null;
          _integrityReport = null;
        });
      }
    } catch (e) {
      debugPrint('[RepairPdfScreen] Error picking file: $e');
      _showErrorSnackBar('Error picking file: $e');
    }
  }

  Future<void> _analyzePDF() async {
    if (!_hasSelectedFile) {
      _showErrorSnackBar('Please select a PDF file');
      return;
    }
    _safeSetState(() {
      _isAnalyzing = true;
      _processingStatus = 'Analyzing PDF...';
    });
    try {
      debugPrint('[RepairPdfScreen] Starting PDF analysis');
      final Uint8List bytes =
          _fileBytes ?? await File(_selectedFilePath!).readAsBytes();
      final effectiveName = _fileName ?? 'document.pdf';
      final analysis = await PDFRepairService.analyzePDFBytes(
        bytes: bytes,
        fileName: effectiveName,
      );
      if (!mounted) return;
      final report = await PDFRepairService.checkIntegrityFromBytes(
        bytes: bytes,
        fileName: effectiveName,
      );
      if (!mounted) return;
      _safeSetState(() {
        _analysisResult = analysis;
        _integrityReport = report;
        _isAnalyzing = false;
        _processingStatus = '';
      });
      debugPrint('[RepairPdfScreen] PDF analysis completed');
    } catch (e) {
      debugPrint('[RepairPdfScreen] Error analyzing PDF: $e');
      _safeSetState(() {
        _isAnalyzing = false;
        _processingStatus = '';
      });
      _showErrorSnackBar('Error analyzing PDF: $e');
    }
  }

  Future<void> _repairPDF() async {
    if (!_hasSelectedFile) {
      _showErrorSnackBar('Please select a PDF file');
      return;
    }
    _safeSetState(() {
      _isProcessing = true;
      _processingStatus = 'Repairing PDF...';
    });
    try {
      debugPrint('[RepairPdfScreen] Starting PDF repair');
      final Uint8List bytes =
          _fileBytes ?? await File(_selectedFilePath!).readAsBytes();
      final fileName = OutputPathHelper.outputFileName(
        sourcePath: _fileName ?? _selectedFilePath ?? 'document.pdf',
        suffix: 'repaired',
        extension: 'pdf',
      );

      final repairedBytes = await PDFRepairService.repairPDFBytes(
        bytes: bytes,
        fileName: fileName,
      );

      if (!mounted) return;
      _safeSetState(() {
        _isProcessing = false;
        _processingStatus = '';
      });

      if (repairedBytes != null) {
        if (kIsWeb) {
          await WebFileSaver.saveFile(
            bytes: repairedBytes,
            fileName: fileName,
          );
          if (!mounted) return;
          _showSuccessSnackBar('PDF repaired and downloaded successfully');
          _showRepairedFileDialogWeb(repairedBytes, fileName);
          return;
        }

        final outputPath = await OutputPathHelper.createWorkingOutputPath(
          fileName: fileName,
          category: OutputCategory.exports,
        );
        final outputFile = File(outputPath);
        await outputFile.writeAsBytes(repairedBytes);
        final savedFile = await OutputPathHelper.exportGeneratedFile(
          sourcePath: outputPath,
          fileName: fileName,
          category: OutputCategory.exports,
        );
        if (!mounted) return;
        debugPrint('[RepairPdfScreen] PDF repair completed successfully');
        _showSuccessSnackBar('PDF repaired successfully');
        _showRepairedFileDialog(
          savedFile.workingPath,
          savedFile.fileName,
          savedFile.displayPath,
        );
      } else {
        debugPrint('[RepairPdfScreen] PDF repair failed');
        _showErrorSnackBar('Failed to repair PDF');
      }
    } catch (e) {
      debugPrint('[RepairPdfScreen] Error repairing PDF: $e');
      _safeSetState(() {
        _isProcessing = false;
        _processingStatus = '';
      });
      _showErrorSnackBar('Error: $e');
    }
  }

  Future<void> _recoverText() async {
    if (!_hasSelectedFile) {
      _showErrorSnackBar('Please select a PDF file');
      return;
    }
    _safeSetState(() {
      _isProcessing = true;
      _processingStatus = 'Recovering text...';
    });
    try {
      debugPrint('[RepairPdfScreen] Starting text recovery');
      final Uint8List bytes =
          _fileBytes ?? await File(_selectedFilePath!).readAsBytes();
      final recoveredTexts =
          await PDFRepairService.recoverTextFromBytes(bytes);
      if (!mounted) return;
      _safeSetState(() {
        _isProcessing = false;
        _processingStatus = '';
      });
      if (recoveredTexts.isNotEmpty) {
        debugPrint(
          '[RepairPdfScreen] Text recovery completed: ${recoveredTexts.length} segments',
        );
        _showRecoveredTextDialog(recoveredTexts);
      } else {
        debugPrint('[RepairPdfScreen] No text could be recovered');
        _showErrorSnackBar('No text could be recovered');
      }
    } catch (e) {
      debugPrint('[RepairPdfScreen] Error recovering text: $e');
      _safeSetState(() {
        _isProcessing = false;
        _processingStatus = '';
      });
      _showErrorSnackBar('Error: $e');
    }
  }

  void _showRepairedFileDialogWeb(Uint8List bytes, String fileName) {
    final colors = context.appColors;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('PDF Repaired Successfully'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your PDF has been repaired and downloaded to your browser.'),
            const SizedBox(height: 16),
            Text(
              'File: $fileName',
              style: TextStyle(fontSize: 12, color: colors.textSecondary),
              overflow: TextOverflow.ellipsis,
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
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (ctx) => PdfViewerScreen(
                    externalBytes: bytes,
                    externalFileName: fileName,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.visibility),
            label: const Text('View PDF'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleShareFile(
    String filePath,
    String fileName,
    String fileType,
  ) async {
    try {
      if (kIsWeb) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File saved successfully')),
        );
      } else if (PlatformHelper.isLinux) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('File saved successfully'),
                const SizedBox(height: 8),
                SelectableText(filePath, style: const TextStyle(fontSize: 10)),
              ],
            ),
            duration: const Duration(seconds: 5),
            action: SnackBarAction(label: 'Dismiss', onPressed: () {}),
          ),
        );
      } else {
        await share_plus.SharePlus.instance.share(
          share_plus.ShareParams(
            files: [XFile(filePath)],
            text: '$fileType: $fileName',
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Share failed: $e');
      }
    }
  }

  void _showSuccessSnackBar(String message) {
    final colors = context.appColors;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: colors.onSuccess),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: colors.onSuccess),
              ),
            ),
          ],
        ),
        backgroundColor: colors.success,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    final colors = context.appColors;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error, color: colors.onError),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: colors.onError),
              ),
            ),
          ],
        ),
        backgroundColor: colors.error,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showRepairedFileDialog(
    String filePath,
    String fileName,
    String displayPath,
  ) {
    final colors = context.appColors;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('PDF Repaired Successfully'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your PDF has been repaired successfully.'),
            const SizedBox(height: 16),
            Text(
              'File: $fileName',
              style: TextStyle(fontSize: 12, color: colors.textSecondary),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              'Saved to: $displayPath',
              style: TextStyle(fontSize: 10, color: colors.textTertiary),
              overflow: TextOverflow.ellipsis,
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
              _handleShareFile(filePath, fileName, 'Repaired PDF');
            },
            icon: const Icon(Icons.share),
            label: const Text('Share'),
          ),
        ],
      ),
    );
  }

  void _showRecoveredTextDialog(List<String> texts) {
    final colors = context.appColors;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Recovered Text'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            itemCount: texts.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: colors.surfaceSecondary,
                  border: Border.all(color: colors.divider),
                ),
                child: Text(
                  texts[index],
                  style: TextStyle(fontSize: 11, color: colors.textPrimary),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(title: const Text('Repair PDF')),
      body: SafeArea(
        child: _isProcessing
            ? _buildProcessingScreen(colors)
            : SingleChildScrollView(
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
                          'Repair Damaged PDF',
                          style: PremiumTypography.headlineLarge.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Inspect corrupt xref tables, rebuild structure, or extract recoverable text locally.',
                          style: PremiumTypography.bodyMedium.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 18),
                        InkWell(
                          onTap: _pickPDFFile,
                          borderRadius: BorderRadius.circular(
                            PremiumSpacing.radiusLg,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 28,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: BorderRadius.circular(
                                PremiumSpacing.radiusLg,
                              ),
                              border: Border.all(
                                color: _hasSelectedFile
                                    ? colors.success.withValues(alpha: 0.45)
                                    : colors.divider,
                              ),
                              boxShadow: PremiumShadows.subtleCard(colors.isDark),
                            ),
                            child: Column(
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
                                    _hasSelectedFile
                                        ? Icons.picture_as_pdf_rounded
                                        : Icons.upload_file_rounded,
                                    size: 22,
                                    color: colors.accent,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  !_hasSelectedFile
                                      ? 'Select a damaged PDF'
                                      : (_fileName ?? 'Selected PDF'),
                                  textAlign: TextAlign.center,
                                  style: PremiumTypography.labelLarge.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  !_hasSelectedFile
                                      ? 'Choose a file to inspect and repair'
                                      : 'Tap to choose a different file',
                                  style: PremiumTypography.bodySmall.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_hasSelectedFile) ...[
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _isAnalyzing ? null : _analyzePDF,
                            icon: _isAnalyzing
                                ? SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: colors.onPrimary,
                                    ),
                                  )
                                : const Icon(Icons.search_rounded, size: 17),
                            label: Text(
                              _isAnalyzing ? 'Analyzing...' : 'Analyze PDF',
                            ),
                          ),
                        ],
                        if (_analysisResult != null) ...[
                          const SizedBox(height: 16),
                          _buildAnalysisCard(colors),
                        ],
                        if (_hasSelectedFile && _analysisResult != null) ...[
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: ElevatedButton.icon(
                                  onPressed: _repairPDF,
                                  icon: const Icon(
                                    Icons.healing_rounded,
                                    size: 17,
                                  ),
                                  label: const Text('Repair PDF'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _recoverText,
                                  child: const Text('Recover Text'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () {
                              setState(() {
                                _selectedFilePath = null;
                                _fileName = null;
                                _analysisResult = null;
                                _integrityReport = null;
                              });
                            },
                            icon: const Icon(Icons.refresh_rounded, size: 17),
                            label: const Text('Reset'),
                          ),
                        ],
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(
                              PremiumSpacing.radiusLg,
                            ),
                            border: Border.all(color: colors.divider),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Repair Steps',
                                style: PremiumTypography.labelLarge.copyWith(
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '1. Select a damaged or unreadable PDF.\n'
                                '2. Run analysis to inspect xref tables and structure.\n'
                                '3. Repair the PDF or extract recoverable text.',
                                style: PremiumTypography.bodySmall.copyWith(
                                  height: 1.55,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildAnalysisCard(AppColorTheme colors) {
    final isCorrupted = _analysisResult!['isCorrupted'] == true;
    final statusColor = isCorrupted ? colors.error : colors.success;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
        border: Border.all(color: statusColor.withValues(alpha: 0.4)),
        boxShadow: PremiumShadows.subtleCard(colors.isDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCorrupted
                    ? Icons.warning_amber_rounded
                    : Icons.check_circle_rounded,
                color: statusColor,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _analysisResult!['message'] ?? '',
                  style: PremiumTypography.labelLarge.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          if (_integrityReport != null) ...[
            const SizedBox(height: 12),
            Divider(height: 1, color: colors.divider),
            const SizedBox(height: 12),
            _buildDetailRow(
              'File Size',
              '${(_integrityReport!.fileSize / 1024).toStringAsFixed(2)} KB',
              colors,
            ),
            _buildDetailRow(
              'Issues Found',
              _integrityReport!.detectedProblems.toString(),
              colors,
            ),
            _buildDetailRow(
              'Severity',
              _integrityReport!.severity,
              colors,
            ),
          ],
          if (_analysisResult!['issues']?.isNotEmpty ?? false) ...[
            const SizedBox(height: 8),
            Text(
              'Detected Issues',
              style: PremiumTypography.labelMedium.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            ...((_analysisResult!['issues'] as List<String>?)?.map(
                  (issue) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '\u2022 ',
                          style: TextStyle(
                            color: colors.textSecondary,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            issue,
                            style: PremiumTypography.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ) ??
                []),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, AppColorTheme colors) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: PremiumTypography.bodySmall.copyWith(
              color: colors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              fontFeatures: PremiumTypography.tabular,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingScreen(AppColorTheme colors) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            strokeWidth: 3,
            color: colors.primary,
          ),
          const SizedBox(height: 20),
          Text(
            _processingStatus.isNotEmpty
                ? _processingStatus
                : 'Processing PDF...',
            style: PremiumTypography.headlineSmall.copyWith(
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'This may take a moment',
            style: PremiumTypography.bodySmall.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
