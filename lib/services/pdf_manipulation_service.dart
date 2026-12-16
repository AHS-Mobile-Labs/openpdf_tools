import 'dart:io';
import 'package:flutter/foundation.dart' show compute, debugPrint, kIsWeb;
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:openpdf_tools/utils/output_path_helper.dart';
import 'package:openpdf_tools/utils/platform_helper.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

Future<Uint8List> _mergePdfBytesIsolate(List<Uint8List> pdfBytesList) async {
  final output = PdfDocument();
  final loadedDocuments = <PdfDocument>[];
  try {
    for (final inputBytes in pdfBytesList) {
      final input = PdfDocument(inputBytes: inputBytes);
      loadedDocuments.add(input);
      for (var pageIndex = 0; pageIndex < input.pages.count; pageIndex++) {
        PdfManipulationService._copyPage(input.pages[pageIndex], output);
        if (kIsWeb && pageIndex % 5 == 4) {
          await Future<void>.delayed(Duration.zero);
        }
      }
      if (kIsWeb) {
        await Future<void>.delayed(Duration.zero);
      }
    }
    final bytes = await output.save();
    return Uint8List.fromList(bytes);
  } finally {
    output.dispose();
    for (final document in loadedDocuments) {
      document.dispose();
    }
  }
}

int _getPageCountFromBytesIsolate(Uint8List bytes) {
  try {
    final doc = PdfDocument(inputBytes: bytes);
    final count = doc.pages.count;
    doc.dispose();
    return count;
  } catch (_) {
    return 0;
  }
}

Future<int> _getPageCountFromFileIsolate(String pdfPath) async {
  final bytes = await File(pdfPath).readAsBytes();
  final document = PdfDocument(inputBytes: bytes);
  try {
    return document.pages.count;
  } finally {
    document.dispose();
  }
}

Future<String> _mergeFilesWithSyncfusionIsolate(
  Map<String, dynamic> args,
) async {
  final pdfPaths = List<String>.from(args['pdfPaths'] as List);
  final outputPath = args['outputPath'] as String;
  final output = PdfDocument();
  final loadedDocuments = <PdfDocument>[];
  try {
    for (final pdfPath in pdfPaths) {
      final inputBytes = await File(pdfPath).readAsBytes();
      final input = PdfDocument(inputBytes: inputBytes);
      loadedDocuments.add(input);
      for (var pageIndex = 0; pageIndex < input.pages.count; pageIndex++) {
        PdfManipulationService._copyPage(input.pages[pageIndex], output);
      }
    }
    await PdfManipulationService._writePdf(output, outputPath);
    return outputPath;
  } finally {
    output.dispose();
    for (final document in loadedDocuments) {
      document.dispose();
    }
  }
}

Future<List<Uint8List>> _splitPdfBytesIsolate(
  Map<String, dynamic> args,
) async {
  final inputBytes = args['inputBytes'] as Uint8List;
  final pages = (args['pages'] as List?)?.cast<int>();
  final input = PdfDocument(inputBytes: inputBytes);
  try {
    final pageCount = input.pages.count;
    if (pageCount <= 0) {
      throw Exception('PDF has no pages');
    }
    final selectedPages = pages != null && pages.isNotEmpty
        ? pages
        : List.generate(pageCount, (i) => i + 1);
    final results = <Uint8List>[];
    for (final pageNumber in selectedPages) {
      if (pageNumber < 1 || pageNumber > pageCount) {
        throw Exception('Page $pageNumber is outside 1-$pageCount');
      }
      final output = PdfDocument();
      try {
        PdfManipulationService._copyPage(input.pages[pageNumber - 1], output);
        final bytes = await output.save();
        results.add(Uint8List.fromList(bytes));
      } finally {
        output.dispose();
      }
      if (kIsWeb) {
        await Future<void>.delayed(Duration.zero);
      }
    }
    return results;
  } finally {
    input.dispose();
  }
}

Future<Uint8List> _splitPdfRangeBytesIsolate(
  Map<String, dynamic> args,
) async {
  final inputBytes = args['inputBytes'] as Uint8List;
  final startPage = args['startPage'] as int;
  final endPage = args['endPage'] as int;
  final input = PdfDocument(inputBytes: inputBytes);
  final output = PdfDocument();
  try {
    final pageCount = input.pages.count;
    if (startPage > pageCount) {
      throw Exception('Start page is outside the PDF page count');
    }
    final end = endPage.clamp(1, pageCount).toInt();
    for (var pageNumber = startPage; pageNumber <= end; pageNumber++) {
      PdfManipulationService._copyPage(input.pages[pageNumber - 1], output);
    }
    final bytes = await output.save();
    return Uint8List.fromList(bytes);
  } finally {
    output.dispose();
    input.dispose();
  }
}

Future<List<String>> _splitFilesWithSyncfusionIsolate(
  Map<String, dynamic> args,
) async {
  final pdfPath = args['pdfPath'] as String;
  final outputPaths = List<String>.from(args['outputPaths'] as List);
  final selectedPages = List<int>.from(args['selectedPages'] as List);
  final input = PdfDocument(inputBytes: await File(pdfPath).readAsBytes());
  try {
    for (var i = 0; i < selectedPages.length; i++) {
      final pageNumber = selectedPages[i];
      final output = PdfDocument();
      try {
        PdfManipulationService._copyPage(input.pages[pageNumber - 1], output);
        await PdfManipulationService._writePdf(output, outputPaths[i]);
      } finally {
        output.dispose();
      }
    }
    return outputPaths;
  } finally {
    input.dispose();
  }
}

Future<String> _splitRangeWithSyncfusionIsolate(
  Map<String, dynamic> args,
) async {
  final pdfPath = args['pdfPath'] as String;
  final startPage = args['startPage'] as int;
  final endPage = args['endPage'] as int;
  final outputPath = args['outputPath'] as String;
  final input = PdfDocument(inputBytes: await File(pdfPath).readAsBytes());
  final output = PdfDocument();
  try {
    final pageCount = input.pages.count;
    if (startPage > pageCount) {
      throw Exception('Start page is outside the PDF page count');
    }
    final end = endPage.clamp(1, pageCount).toInt();
    for (var pageNumber = startPage; pageNumber <= end; pageNumber++) {
      PdfManipulationService._copyPage(input.pages[pageNumber - 1], output);
    }
    await PdfManipulationService._writePdf(output, outputPath);
    return outputPath;
  } finally {
    output.dispose();
    input.dispose();
  }
}

class PdfManipulationService {
  static const platform = MethodChannel('com.openpdf.tools/pdfManipulation');
  static final Map<String, bool> _toolAvailabilityCache = <String, bool>{};

  static Future<bool> _isToolAvailable(String executable) async {
    if (!PlatformHelper.isDesktop) return false;
    final cached = _toolAvailabilityCache[executable];
    if (cached != null) return cached;
    var available = false;
    try {
      final probeCmd = PlatformHelper.isWindows ? 'where' : 'which';
      final result = await Process.run(probeCmd, [executable]);
      available = result.exitCode == 0;
    } catch (_) {
      available = false;
    }
    _toolAvailabilityCache[executable] = available;
    return available;
  }

  static Future<Uint8List> mergePdfBytes(List<Uint8List> pdfBytesList) async {
    if (pdfBytesList.length < 2) {
      throw Exception('Please select at least 2 PDF files to merge');
    }
    return compute(_mergePdfBytesIsolate, pdfBytesList);
  }

  static int getPageCountFromBytes(Uint8List bytes) =>
      _getPageCountFromBytesIsolate(bytes);

  static Future<int> getPageCountFromBytesAsync(Uint8List bytes) =>
      compute(_getPageCountFromBytesIsolate, bytes);

  static Future<String> mergePdfs(List<String> pdfPaths) async {
    if (pdfPaths.isEmpty) {
      throw Exception('No PDF files provided for merging');
    }
    if (pdfPaths.length == 1) {
      throw Exception('Please select at least 2 PDF files to merge');
    }
    try {
      if (kIsWeb) {
        throw Exception(
          'PDF merging via file paths is not supported on web. Use mergePdfBytes instead.',
        );
      }
      final tempDir = await getTemporaryDirectory();
      if (!await tempDir.exists()) {
        await tempDir.create(recursive: true);
      }
      final outputPath = await OutputPathHelper.createWorkingOutputPath(
        fileName: OutputPathHelper.outputFileName(
          sourcePath: pdfPaths.first,
          suffix: 'merged',
          extension: 'pdf',
        ),
        category: OutputCategory.exports,
      );
      debugPrint(
        '[PdfManipulation] Merging ${pdfPaths.length} PDFs to: $outputPath',
      );
      for (final pdfPath in pdfPaths) {
        final file = File(pdfPath);
        if (!await file.exists()) {
          throw Exception('File not found: $pdfPath');
        }
      }
      if (PlatformHelper.isDesktop) {
        final qpdfResult = await _tryMergeWithQpdf(pdfPaths, outputPath);
        if (qpdfResult != null) {
          return qpdfResult;
        }
        final pdfttkResult = await _tryMergeWithPdftk(pdfPaths, outputPath);
        if (pdfttkResult != null) {
          return pdfttkResult;
        }
        final gsResult = await _tryMergeWithGhostscript(pdfPaths, outputPath);
        if (gsResult != null) {
          return gsResult;
        }
      }
      return await _mergeWithSyncfusion(pdfPaths, outputPath);
    } catch (e) {
      throw Exception('Failed to merge PDFs: $e');
    }
  }

  static Future<String> _mergeWithSyncfusion(
    List<String> pdfPaths,
    String outputPath,
  ) {
    return compute(_mergeFilesWithSyncfusionIsolate, <String, dynamic>{
      'pdfPaths': pdfPaths,
      'outputPath': outputPath,
    });
  }

  static Future<String?> _tryMergeWithQpdf(
    List<String> pdfPaths,
    String outputPath,
  ) async {
    if (!await _isToolAvailable('qpdf')) return null;
    try {
      final args = ['--empty', '--pages'];
      for (final pdfPath in pdfPaths) {
        args.addAll([pdfPath, '1-z']);
      }
      args.addAll(['--', outputPath]);
      final result = await Process.run('qpdf', args);
      if (result.exitCode == 0) {
        return outputPath;
      }
    } catch (_) {}
    return null;
  }

  static Future<String?> _tryMergeWithPdftk(
    List<String> pdfPaths,
    String outputPath,
  ) async {
    if (!await _isToolAvailable('pdftk')) return null;
    try {
      final args = [...pdfPaths, 'cat', 'output', outputPath];
      final result = await Process.run('pdftk', args);
      if (result.exitCode == 0) {
        return outputPath;
      }
    } catch (_) {}
    return null;
  }

  static Future<String?> _tryMergeWithGhostscript(
    List<String> pdfPaths,
    String outputPath,
  ) async {
    if (!await _isToolAvailable('gs')) return null;
    try {
      final outDir = File(outputPath).parent;
      if (!await outDir.exists()) {
        await outDir.create(recursive: true);
      }
      final args = [
        '-sDEVICE=pdfwrite',
        '-dNOPAUSE',
        '-dBATCH',
        '-dSAFER',
        '-dCompatibilityLevel=1.4',
        '-dPDFSETTINGS=/ebook',
        '-dEmbedAllFonts=true',
        '-dSubsetFonts=true',
        '-dAutoRotatePages=/None',
        '-dMonoImageResolution=300',
        '-dMonoImageDownsampleType=/Subsample',
        '-dGrayImageResolution=300',
        '-dGrayImageDownsampleType=/Subsample',
        '-dColorImageResolution=300',
        '-dColorImageDownsampleType=/Subsample',
        '-sOutputFile=$outputPath',
        ...pdfPaths,
      ];
      final result = await Process.run('gs', args);
      if (result.exitCode == 0) {
        return outputPath;
      }
    } catch (_) {}
    return null;
  }

  static Future<List<Uint8List>> splitPdfBytes(
    Uint8List inputBytes, {
    List<int>? pages,
  }) {
    return compute(_splitPdfBytesIsolate, <String, dynamic>{
      'inputBytes': inputBytes,
      'pages': pages,
    });
  }

  static Future<Uint8List> splitPdfRangeBytes(
    Uint8List inputBytes, {
    required int startPage,
    required int endPage,
  }) {
    return compute(_splitPdfRangeBytesIsolate, <String, dynamic>{
      'inputBytes': inputBytes,
      'startPage': startPage,
      'endPage': endPage,
    });
  }

  static Future<List<String>> splitPdf(
    String pdfPath, {
    List<int>? pages,
  }) async {
    try {
      if (kIsWeb) {
        throw Exception(
          'PDF splitting via file paths is not supported on web. Use splitPdfBytes instead.',
        );
      }
      final file = File(pdfPath);
      if (!await file.exists()) {
        throw Exception('File not found: $pdfPath');
      }
      final tempDir = await getTemporaryDirectory();
      if (!await tempDir.exists()) {
        await tempDir.create(recursive: true);
      }
      if (PlatformHelper.isDesktop &&
          (await _isToolAvailable('qpdf') ||
              await _isToolAvailable('pdftk') ||
              await _isToolAvailable('gs'))) {
        final selectedPages = pages != null && pages.isNotEmpty
            ? pages
            : List.generate(await _getPageCount(pdfPath), (i) => i + 1);
        if (selectedPages.isNotEmpty) {
          final ts = DateTime.now().millisecondsSinceEpoch;
          final outputPaths = <String>[];
          for (final pageNum in selectedPages) {
            final outputPath = '${tempDir.path}/page_${pageNum}_$ts.pdf';
            final success = await _extractPagesTool(pdfPath, outputPath, [
              pageNum,
            ]);
            if (success) {
              outputPaths.add(outputPath);
            }
          }
          if (outputPaths.isNotEmpty) return outputPaths;
        }
      }
      return await _splitWithSyncfusion(pdfPath, pages: pages);
    } catch (e) {
      throw Exception('Failed to split PDF: $e');
    }
  }

  static Future<List<String>> _splitWithSyncfusion(
    String pdfPath, {
    List<int>? pages,
  }) async {
    final pageCount = await compute(_getPageCountFromFileIsolate, pdfPath);
    if (pageCount <= 0) {
      throw Exception('PDF has no pages');
    }
    final selectedPages = pages != null && pages.isNotEmpty
        ? pages
        : List.generate(pageCount, (i) => i + 1);
    final outputPaths = <String>[];
    for (final pageNumber in selectedPages) {
      if (pageNumber < 1 || pageNumber > pageCount) {
        throw Exception('Page $pageNumber is outside 1-$pageCount');
      }
      outputPaths.add(
        await OutputPathHelper.createWorkingOutputPath(
          fileName:
              '${p.basenameWithoutExtension(pdfPath)}_page_$pageNumber.pdf',
          category: OutputCategory.exports,
        ),
      );
    }
    return compute(_splitFilesWithSyncfusionIsolate, <String, dynamic>{
      'pdfPath': pdfPath,
      'outputPaths': outputPaths,
      'selectedPages': selectedPages,
    });
  }

  static Future<String> splitPdfRange(
    String pdfPath, {
    required int startPage,
    required int endPage,
  }) async {
    try {
      final file = File(pdfPath);
      if (!await file.exists()) {
        throw Exception('File not found: $pdfPath');
      }
      if (startPage < 1 || endPage < 1 || startPage > endPage) {
        throw Exception('Invalid page range: $startPage to $endPage');
      }
      final outputPath = await OutputPathHelper.createWorkingOutputPath(
        fileName: 'extracted_${DateTime.now().millisecondsSinceEpoch}.pdf',
        category: OutputCategory.exports,
      );
      if (PlatformHelper.isDesktop) {
        final pages = List.generate(
          endPage - startPage + 1,
          (i) => startPage + i,
        );
        final success = await _extractPagesTool(pdfPath, outputPath, pages);
        if (success) {
          return outputPath;
        }
      }
      return await _splitRangeWithSyncfusion(
        pdfPath,
        startPage: startPage,
        endPage: endPage,
        outputPath: outputPath,
      );
    } catch (e) {
      throw Exception('Failed to split PDF range: $e');
    }
  }

  static Future<String> _splitRangeWithSyncfusion(
    String pdfPath, {
    required int startPage,
    required int endPage,
    required String outputPath,
  }) {
    return compute(_splitRangeWithSyncfusionIsolate, <String, dynamic>{
      'pdfPath': pdfPath,
      'startPage': startPage,
      'endPage': endPage,
      'outputPath': outputPath,
    });
  }

  static void _copyPage(PdfPage sourcePage, PdfDocument outputDocument) {
    final pageSize = sourcePage.size;
    final isLandscape = pageSize.width > pageSize.height;
    final section = outputDocument.sections!.add();
    section.pageSettings.setMargins(0);
    section.pageSettings.orientation = isLandscape
        ? PdfPageOrientation.landscape
        : PdfPageOrientation.portrait;
    section.pageSettings.size = Size(pageSize.width, pageSize.height);
    try {
      section.pageSettings.rotate = sourcePage.rotation;
    } catch (_) {}

    final template = sourcePage.createTemplate();
    final outputPage = section.pages.add();
    try {
      outputPage.rotation = sourcePage.rotation;
    } catch (_) {}
    outputPage.graphics.drawPdfTemplate(
      template,
      Offset.zero,
      Size(pageSize.width, pageSize.height),
    );
  }

  static Future<void> _writePdf(PdfDocument document, String outputPath) async {
    final outputFile = File(outputPath);
    await outputFile.parent.create(recursive: true);
    final bytes = await document.save();
    await outputFile.writeAsBytes(bytes, flush: true);
  }

  static Future<bool> _extractPagesTool(
    String inputPath,
    String outputPath,
    List<int> pages,
  ) async {
    if (!PlatformHelper.isDesktop) return false;
    try {
      if (await _tryQpdfExtract(inputPath, outputPath, pages)) {
        return true;
      }
      if (await _tryPdfttkExtract(inputPath, outputPath, pages)) {
        return true;
      }
      if (await _tryGhostscriptExtract(inputPath, outputPath, pages)) {
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> _tryQpdfExtract(
    String inputPath,
    String outputPath,
    List<int> pages,
  ) async {
    if (!await _isToolAvailable('qpdf')) return false;
    try {
      final pageSpec = pages.join(',');
      final args = ['--pages', inputPath, pageSpec, '--', outputPath];
      final result = await Process.run('qpdf', args);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> _tryPdfttkExtract(
    String inputPath,
    String outputPath,
    List<int> pages,
  ) async {
    if (!await _isToolAvailable('pdftk')) return false;
    try {
      final args = [
        inputPath,
        'cat',
        ...pages.map((page) => page.toString()),
        'output',
        outputPath,
      ];
      final result = await Process.run('pdftk', args);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> _tryGhostscriptExtract(
    String inputPath,
    String outputPath,
    List<int> pages,
  ) async {
    if (!await _isToolAvailable('gs')) return false;
    try {
      final outDir = File(outputPath).parent;
      if (!await outDir.exists()) {
        await outDir.create(recursive: true);
      }
      final args = [
        '-sDEVICE=pdfwrite',
        '-dNOPAUSE',
        '-dBATCH',
        '-dSAFER',
        '-dFirstPage=${pages.first}',
        '-dLastPage=${pages.last}',
        '-sOutputFile=$outputPath',
        inputPath,
      ];
      final result = await Process.run('gs', args);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  static Future<int> getPageCount(String pdfPath) => _getPageCount(pdfPath);

  static Future<int> _getPageCount(String pdfPath) async {
    try {
      try {
        return await compute(_getPageCountFromFileIsolate, pdfPath);
      } catch (e) {
        debugPrint('[PdfManipulation] Dart page count failed: $e');
      }
      if (PlatformHelper.isAndroid) {
        try {
          final result = await platform.invokeMethod<int>('getPageCount', {
            'inputPath': pdfPath,
          });
          if (result != null && result > 0) {
            return result;
          }
        } catch (e) {
          debugPrint('[PdfManipulation] Native page count failed: $e');
        }
      } else if (PlatformHelper.isDesktop) {
        if (await _isToolAvailable('pdfinfo')) {
          final result = await Process.run('pdfinfo', [pdfPath]);
          if (result.exitCode == 0) {
            final lines = result.stdout.toString().split('\n');
            for (final line in lines) {
              if (line.contains('Pages:')) {
                final pages = line.replaceAll(RegExp(r'[^\d]'), '');
                return int.tryParse(pages) ?? 0;
              }
            }
          }
        }
        if (await _isToolAvailable('qpdf')) {
          final qpdfResult = await Process.run('qpdf', [
            '--show-npages',
            pdfPath,
          ]);
          if (qpdfResult.exitCode == 0) {
            final count = int.tryParse(qpdfResult.stdout.toString().trim());
            return count ?? 0;
          }
        }
        if (await _isToolAvailable('identify')) {
          final identifyResult = await Process.run('identify', [pdfPath]);
          if (identifyResult.exitCode == 0) {
            final output = identifyResult.stdout.toString();
            final matches = RegExp(r'(\d+)\]').allMatches(output);
            if (matches.isNotEmpty) {
              final lastMatch = matches.last.group(1);
              return int.tryParse(lastMatch ?? '1') ?? 1;
            }
          }
        }
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }
}
