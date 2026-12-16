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

class MergePdfScreen extends StatefulWidget {
  const MergePdfScreen({super.key});
  @override
  State<MergePdfScreen> createState() => _MergePdfScreenState();
}

class _PdfFileInfo {
  final String path;
  final String name;
  final int sizeInBytes;
  final int? pageCount;
  final DateTime addedAt;
  final Uint8List? bytes;

  _PdfFileInfo({
    required this.path,
    required this.name,
    required this.sizeInBytes,
    this.pageCount,
    required this.addedAt,
    this.bytes,
  });

  _PdfFileInfo copyWith({int? pageCount}) {
    return _PdfFileInfo(
      path: path,
      name: name,
      sizeInBytes: sizeInBytes,
      pageCount: pageCount ?? this.pageCount,
      addedAt: addedAt,
      bytes: bytes,
    );
  }

  String get sizeDisplay {
    final String sizeStr;
    if (sizeInBytes < 1024) {
      sizeStr = '$sizeInBytes B';
    } else if (sizeInBytes < 1024 * 1024) {
      sizeStr = '${(sizeInBytes / 1024).toStringAsFixed(1)} KB';
    } else {
      sizeStr = '${(sizeInBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    if (pageCount != null && pageCount! > 0) {
      return '$pageCount ${pageCount == 1 ? 'page' : 'pages'} • $sizeStr';
    }
    return sizeStr;
  }
}

class _MergePdfScreenState extends State<MergePdfScreen> {
  final List<_PdfFileInfo> _selectedPdfs = [];
  bool _isProcessing = false;
  String? _errorMessage;
  static const int _maxFileSizeBytes = 100 * 1024 * 1024;
  static const int _maxTotalSizeBytes = 500 * 1024 * 1024;

  Future<void> _pickMultiplePdfs() async {
    try {
      final pickedFiles = await PlatformFileHandler.pickMultiplePlatformFiles(
        dialogTitle: 'Choose PDFs to merge',
      );
      if (!mounted) return;
      if (pickedFiles.isNotEmpty) {
        int added = 0;
        for (final picked in pickedFiles) {
          if (!mounted) return;
          if (kIsWeb) {
            if (picked.bytes != null &&
                await _addPdfData(
                  picked.name,
                  picked.size,
                  picked.bytes!,
                  showSnackBar: false,
                )) {
              added++;
            }
          } else if (picked.path != null) {
            if (await _addPdfFile(picked.path!, showSnackBar: false)) {
              added++;
            }
          }
        }
        if (added > 0) {
          if (!mounted) return;
          final colors = context.appColors;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Added $added PDF file(s)',
                style: TextStyle(color: colors.onSuccess),
              ),
              backgroundColor: colors.success,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorMessage('Error picking files: $e');
    }
  }

  Future<bool> _addPdfData(
    String fileName,
    int fileSize,
    Uint8List bytes, {
    bool showSnackBar = true,
  }) async {
    if (fileSize > _maxFileSizeBytes) {
      _showErrorMessage(
        'File too large (${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB). Max: 100 MB',
      );
      return false;
    }
    final totalSize =
        _selectedPdfs.fold<int>(0, (sum, pdf) => sum + pdf.sizeInBytes) +
        fileSize;
    if (totalSize > _maxTotalSizeBytes) {
      _showErrorMessage('Total size would exceed 500 MB limit');
      return false;
    }
    if (_selectedPdfs.any(
      (pdf) => pdf.name == fileName && pdf.sizeInBytes == fileSize,
    )) {
      _showErrorMessage('File already added: $fileName');
      return false;
    }
    final count = await PdfManipulationService.getPageCountFromBytesAsync(bytes);
    if (!mounted) return false;
    setState(() {
      _selectedPdfs.add(
        _PdfFileInfo(
          path: fileName,
          name: fileName,
          sizeInBytes: fileSize,
          pageCount: count > 0 ? count : null,
          addedAt: DateTime.now(),
          bytes: bytes,
        ),
      );
      _errorMessage = null;
    });
    if (showSnackBar) {
      final colors = context.appColors;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Added: $fileName',
            style: TextStyle(color: colors.onSuccess),
          ),
          backgroundColor: colors.success,
          duration: const Duration(seconds: 2),
        ),
      );
    }
    return true;
  }

  Future<bool> _addPdfFile(String filePath, {bool showSnackBar = true}) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        if (mounted) _showErrorMessage('File not found: $filePath');
        return false;
      }
      final fileSize = await file.length();
      if (!mounted) return false;
      if (fileSize > _maxFileSizeBytes) {
        _showErrorMessage(
          'File too large (${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB). Max: 100 MB',
        );
        return false;
      }
      final totalSize =
          _selectedPdfs.fold<int>(0, (sum, pdf) => sum + pdf.sizeInBytes) +
          fileSize;
      if (totalSize > _maxTotalSizeBytes) {
        _showErrorMessage('Total size would exceed 500 MB limit');
        return false;
      }
      final fileName = p.basename(file.path);
      if (_selectedPdfs.any((pdf) => pdf.path == file.path)) {
        _showErrorMessage('File already added: $fileName');
        return false;
      }
      setState(() {
        _selectedPdfs.add(
          _PdfFileInfo(
            path: file.path,
            name: fileName,
            sizeInBytes: fileSize,
            addedAt: DateTime.now(),
          ),
        );
        _errorMessage = null;
      });
      _loadPageCount(file.path);
      if (showSnackBar) {
        final colors = context.appColors;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Added: $fileName',
              style: TextStyle(color: colors.onSuccess),
            ),
            backgroundColor: colors.success,
            duration: const Duration(seconds: 2),
          ),
        );
      }
      return true;
    } catch (e) {
      _showErrorMessage('Error adding file: $e');
      return false;
    }
  }

  void _loadPageCount(String path) {
    PdfManipulationService.getPageCount(path).then((count) {
      if (!mounted || count <= 0) return;
      setState(() {
        final idx = _selectedPdfs.indexWhere((p) => p.path == path);
        if (idx != -1) {
          _selectedPdfs[idx] = _selectedPdfs[idx].copyWith(pageCount: count);
        }
      });
    }).catchError((_) {});
  }

  void _showErrorMessage(String message) {
    final colors = context.appColors;
    setState(() => _errorMessage = message);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(color: colors.onError),
        ),
        backgroundColor: colors.error,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _mergePdfs() async {
    if (_selectedPdfs.length < 2) {
      _showErrorMessage('Please select at least 2 PDF files');
      return;
    }
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });
    try {
      if (kIsWeb) {
        final bytesList = <Uint8List>[];
        for (final pdf in _selectedPdfs) {
          if (pdf.bytes != null) {
            bytesList.add(pdf.bytes!);
          }
        }
        if (bytesList.length < 2) {
          throw Exception('Could not read bytes for the selected PDFs');
        }
        final mergedBytes = await PdfManipulationService.mergePdfBytes(bytesList);
        final fileName = 'merged_${DateTime.now().millisecondsSinceEpoch}.pdf';
        await WebFileSaver.saveFile(bytes: mergedBytes, fileName: fileName);
        if (!mounted) return;
        setState(() {
          _isProcessing = false;
        });
        _showSuccessDialog(
          ExportedFile(
            workingPath: fileName,
            displayPath: fileName,
            fileName: fileName,
            isUserVisible: true,
          ),
          webBytes: mergedBytes,
        );
        return;
      }

      final pdfPaths = <String>[for (final pdf in _selectedPdfs) pdf.path];
      final outputPath = await PdfManipulationService.mergePdfs(pdfPaths);
      final savedFile = await OutputPathHelper.exportGeneratedFile(
        sourcePath: outputPath,
        fileName: p.basename(outputPath),
        category: OutputCategory.exports,
      );
      int savedBytes = 0;
      try {
        final f = File(savedFile.workingPath);
        if (await f.exists()) {
          savedBytes = await f.length();
        }
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
      });
      _showSuccessDialog(savedFile, savedBytes: savedBytes);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
      });
      String errorMessage = 'Failed to merge PDFs: $e';
      if (e.toString().contains('MissingPluginException')) {
        errorMessage =
            'PDF merge feature not available on this device. Please try a different method or update the app.';
      } else if (e.toString().contains('Permission denied')) {
        errorMessage =
            'Permission denied: Unable to access PDF files. Please check storage permissions.';
      } else if (e.toString().contains('File not found')) {
        errorMessage =
            'One or more PDF files could not be accessed. Please select the files again.';
      }
      setState(() => _errorMessage = errorMessage);
      _showErrorMessage(errorMessage);
    }
  }

  void _showSuccessDialog(
    ExportedFile savedFile, {
    Uint8List? webBytes,
    int? savedBytes,
  }) {
    final colors = context.appColors;
    final resolvedBytes = webBytes?.length ?? savedBytes ?? 0;
    final sizeDisplay = resolvedBytes > 0
        ? PlatformFileHandler.getHumanReadableFileSize(resolvedBytes)
        : _getTotalSizeDisplay();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Merge Successful'),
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
                    'Successfully merged ${_selectedPdfs.length} PDFs',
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
                    'File Size: $sizeDisplay',
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    kIsWeb ? 'Downloaded to browser' : 'Saved to: ${savedFile.displayPath}',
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
              _openMergedPdf(savedFile.workingPath, webBytes: webBytes);
            },
            icon: const Icon(Icons.visibility),
            label: const Text('View'),
          ),
        ],
      ),
    );
  }

  void _openMergedPdf(String outputPath, {Uint8List? webBytes}) {
    if (kIsWeb) {
      if (webBytes != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PdfViewerScreen(
              externalBytes: webBytes,
              externalFileName: outputPath,
            ),
          ),
        );
      }
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfViewerScreen(externalFile: File(outputPath)),
      ),
    );
  }

  String _getTotalSizeDisplay() {
    final totalBytes = _selectedPdfs.fold<int>(
      0,
      (sum, pdf) => sum + pdf.sizeInBytes,
    );
    return _PdfFileInfo(
      path: '',
      name: '',
      sizeInBytes: totalBytes,
      addedAt: DateTime.now(),
    ).sizeDisplay;
  }

  void _removePdf(int index) {
    final colors = context.appColors;
    setState(() {
      _selectedPdfs.removeAt(index);
      _errorMessage = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'File removed',
          style: TextStyle(color: colors.onError),
        ),
        backgroundColor: colors.warning,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _reorderPdfs(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final item = _selectedPdfs.removeAt(oldIndex);
      _selectedPdfs.insert(newIndex, item);
    });
  }

  void _clearAll() {
    final colors = context.appColors;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Files?'),
        content: const Text(
          'This will remove all selected PDFs. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _selectedPdfs.clear();
                _errorMessage = null;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'All files cleared',
                    style: TextStyle(color: colors.onError),
                  ),
                  backgroundColor: colors.warning,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip({
    required IconData icon,
    required String label,
    required AppColorTheme colors,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: colors.surfaceSecondary,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: colors.accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: PremiumTypography.labelSmall.copyWith(
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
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

  Widget _buildSelectedList(AppColorTheme colors) {
    if (_selectedPdfs.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.divider),
        ),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: colors.accentSoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.picture_as_pdf_outlined,
                color: colors.accent,
                size: 34,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Add at least 2 PDFs',
              style: PremiumTypography.headlineSmall.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Files stay in the order shown here. Drag to reorder before merging.',
              textAlign: TextAlign.center,
              style: PremiumTypography.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ReorderableListView.builder(
      shrinkWrap: true,
      buildDefaultDragHandles: false,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _selectedPdfs.length,
      // ignore: deprecated_member_use
      onReorder: _reorderPdfs,
      itemBuilder: (context, index) {
        final pdf = _selectedPdfs[index];
        return Container(
          key: ValueKey(pdf.path),
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors.divider),
          ),
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: index,
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: colors.accentSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: PremiumTypography.labelLarge.copyWith(
                        color: colors.accent,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pdf.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PremiumTypography.labelLarge.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pdf.sizeDisplay,
                      style: PremiumTypography.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Remove',
                onPressed: () => _removePdf(index),
              ),
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: const EdgeInsets.only(left: 4, right: 6),
                  child: Icon(
                    Icons.drag_handle_rounded,
                    color: colors.textSecondary,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomBar(AppColorTheme colors) {
    final canMerge = !_isProcessing && _selectedPdfs.length >= 2;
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
                    onPressed: _isProcessing ? null : _pickMultiplePdfs,
                    icon: const Icon(Icons.add, size: 17),
                    label: const Text('Add PDFs'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: canMerge ? _mergePdfs : null,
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
                        : const Icon(Icons.merge_type, size: 17),
                    label: Text(
                      _isProcessing
                          ? 'Merging...'
                          : _selectedPdfs.length < 2
                          ? 'Select 2 PDFs'
                          : 'Merge ${_selectedPdfs.length} PDFs',
                    ),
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
        title: const Text('Merge PDFs'),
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
                  'Combine PDFs',
                  style: PremiumTypography.headlineLarge.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Add files, arrange their order, then create one clean PDF.',
                  style: PremiumTypography.bodyMedium.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildStatusChip(
                      icon: Icons.picture_as_pdf,
                      label: '${_selectedPdfs.length} selected',
                      colors: colors,
                    ),
                    if (_selectedPdfs.any((p) => p.pageCount != null && p.pageCount! > 0)) ...[
                      _buildStatusChip(
                        icon: Icons.layers_outlined,
                        label: () {
                          final totalPages = _selectedPdfs.fold<int>(
                            0,
                            (sum, p) => sum + (p.pageCount ?? 0),
                          );
                          return '$totalPages ${totalPages == 1 ? 'page' : 'pages'}';
                        }(),
                        colors: colors,
                      ),
                    ],
                    _buildStatusChip(
                      icon: Icons.storage,
                      label: _getTotalSizeDisplay(),
                      colors: colors,
                    ),
                  ],
                ),
                if (_isProcessing) ...[
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(),
                ],
                _buildErrorBanner(colors),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Merge Order',
                        style: PremiumTypography.headlineSmall.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    if (_selectedPdfs.isNotEmpty)
                      TextButton.icon(
                        onPressed: _isProcessing ? null : _clearAll,
                        icon: const Icon(Icons.clear_all, size: 18),
                        label: const Text('Clear'),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildSelectedList(colors),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
