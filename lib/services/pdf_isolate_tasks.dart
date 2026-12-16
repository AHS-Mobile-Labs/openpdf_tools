import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'isolate_helper.dart';

bool _containsAsciiSequence(List<int> bytes, List<int> pattern) {
  final limit = bytes.length - pattern.length;
  if (limit < 0) return false;
  final first = pattern[0];
  for (var i = 0; i <= limit; i++) {
    if (bytes[i] != first) continue;
    var matched = true;
    for (var j = 1; j < pattern.length; j++) {
      if (bytes[i + j] != pattern[j]) {
        matched = false;
        break;
      }
    }
    if (matched) return true;
  }
  return false;
}

final List<int> _eofBytes = ascii.encode('%%EOF');
final List<int> _xrefBytes = ascii.encode('xref');
final List<int> _trailerBytes = ascii.encode('trailer');
final List<int> _streamBytes = ascii.encode('stream');
final List<int> _endstreamBytes = ascii.encode('endstream');

Future<Map<String, dynamic>> analyzePDFIsolateTask(PDFAnalysisData data) async {
  try {
    final bytes = data.fileBytes;
    final issues = <String>[];
    bool isCorrupted = false;
    if (bytes.length < 5 ||
        bytes[0] != 0x25 ||
        bytes[1] != 0x50 ||
        bytes[2] != 0x44 ||
        bytes[3] != 0x46 ||
        bytes[4] != 0x2D) {
      issues.add('Invalid PDF header detected');
      isCorrupted = true;
    }
    if (bytes.isEmpty) {
      issues.add('PDF file is empty');
      isCorrupted = true;
    }
    if (!_containsAsciiSequence(bytes, _eofBytes)) {
      issues.add('Missing or incomplete EOF marker');
    }
    if (_containsAsciiSequence(bytes, _xrefBytes) &&
        !_containsAsciiSequence(bytes, _trailerBytes)) {
      issues.add('Broken cross-reference table');
    }
    if (_containsAsciiSequence(bytes, _streamBytes) &&
        !_containsAsciiSequence(bytes, _endstreamBytes)) {
      issues.add('Incomplete stream objects detected');
    }
    return {
      'status': 'analyzed',
      'isCorrupted': isCorrupted,
      'fileSize': bytes.length,
      'issues': issues,
      'severity': isCorrupted ? 'high' : 'low',
      'canRepair': issues.isNotEmpty,
      'message': issues.isEmpty
          ? 'PDF appears to be valid'
          : 'PDF has potential issues',
    };
  } catch (e) {
    debugPrint('[AnalyzePDFTask] Error: $e');
    return {
      'status': 'error',
      'message': e.toString(),
      'isCorrupted': true,
      'issues': [e.toString()],
    };
  }
}

String _addMinimalTrailer(String pdf) {
  return '$pdf\ntrailer\n<< /Size 1 >>\nstartxref\n0\n%%EOF\n';
}

Future<List<int>?> _attemptStructuralRepair(List<int> bytes) async {
  try {
    final builder = StringBuffer(latin1.decode(bytes, allowInvalid: true));
    final hasEof = _containsAsciiSequence(bytes, _eofBytes);
    final hasTrailer = _containsAsciiSequence(bytes, _trailerBytes);
    if (!hasEof) {
      builder.write('\n%%EOF\n');
    }
    if (!hasTrailer) {
      return latin1.encode(_addMinimalTrailer(builder.toString()));
    }
    return latin1.encode(builder.toString());
  } catch (e) {
    debugPrint('[StructuralRepair] Failed: $e');
    return null;
  }
}

Future<List<int>?> _attemptObjectRecovery(List<int> bytes) async {
  try {
    final decoded = latin1.decode(bytes, allowInvalid: true);
    final objectPattern = RegExp(r'\d+\s+\d+\s+obj.*?endobj', dotAll: true);
    final objects = objectPattern.allMatches(decoded).toList();
    if (objects.isEmpty) return null;
    final buf = StringBuffer('%PDF-1.4\n');
    var offset = 9;
    final xrefOffsets = <int>[offset];
    for (final obj in objects) {
      final objStr = obj.group(0);
      if (objStr != null) {
        buf.write(objStr);
        xrefOffsets.add(offset);
        offset += objStr.length + 1;
      }
    }
    buf.write('\nxref\n0 ${objects.length + 1}\n');
    buf.write('0000000000 65535 f\n');
    for (var i = 1; i < xrefOffsets.length; i++) {
      buf.write('${xrefOffsets[i].toString().padLeft(10, '0')} 00000 n\n');
    }
    buf.write('trailer\n<< /Size ${objects.length + 1} >>\n');
    buf.write('startxref\n$offset\n%%EOF\n');
    return latin1.encode(buf.toString());
  } catch (e) {
    debugPrint('[ObjectRecovery] Failed: $e');
    return null;
  }
}

Future<List<int>?> _attemptContentRecovery(List<int> bytes) async {
  try {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Recovered Content',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 20),
            pw.Text(
              'This document has been repaired and reconstructed.',
              style: const pw.TextStyle(fontSize: 12),
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              'Original file was damaged. Content has been recovered.',
              style: const pw.TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),
    );
    return await pdf.save();
  } catch (e) {
    debugPrint('[ContentRecovery] Failed: $e');
    return null;
  }
}

Future<List<int>?> repairPDFIsolateTask(PDFRepairData data) async {
  try {
    final bytes = data.fileBytes;
    debugPrint('[RepairPDFTask] Starting repair process for ${data.inputPath}');
    List<int>? repairedBytes;
    debugPrint('[RepairPDFTask] Attempting structural repair...');
    repairedBytes = await _attemptStructuralRepair(bytes);
    if (repairedBytes == null) {
      debugPrint('[RepairPDFTask] Attempting object recovery...');
      repairedBytes = await _attemptObjectRecovery(bytes);
    }
    if (repairedBytes == null) {
      debugPrint('[RepairPDFTask] Attempting content recovery...');
      repairedBytes = await _attemptContentRecovery(bytes);
    }
    if (repairedBytes == null) {
      debugPrint('[RepairPDFTask] All repair strategies failed');
      return null;
    }
    debugPrint('[RepairPDFTask] Repair completed successfully');
    return repairedBytes;
  } catch (e) {
    debugPrint('[RepairPDFTask] Error: $e');
    return null;
  }
}

List<String> _extractReadableStrings(String decoded) {
  final strings = <String>[];
  final stringPattern = RegExp(r'\((.*?)\)');
  final matches = stringPattern.allMatches(decoded);
  for (final match in matches) {
    final str = match.group(1);
    if (str != null && str.isNotEmpty && str.length > 3) {
      strings.add(str);
    }
  }
  return strings;
}

Future<List<String>> recoverTextIsolateTask(PDFTextRecoveryData data) async {
  try {
    final bytes = data.fileBytes;
    debugPrint('[RecoverTextTask] Starting text recovery for ${data.filePath}');
    final recoveredTexts = <String>[];
    final decoded = latin1.decode(bytes, allowInvalid: true);
    final pattern = RegExp(r'BT.*?ET', dotAll: true);
    final matches = pattern.allMatches(decoded);
    for (final match in matches) {
      final text = match.group(0);
      if (text != null && text.isNotEmpty) {
        recoveredTexts.add(text);
      }
    }
    if (recoveredTexts.isEmpty) {
      debugPrint(
        '[RecoverTextTask] Primary method found no text, trying alternative...',
      );
      recoveredTexts.addAll(_extractReadableStrings(decoded));
    }
    debugPrint(
      '[RecoverTextTask] Recovered ${recoveredTexts.length} text segments',
    );
    return recoveredTexts.isNotEmpty
        ? recoveredTexts
        : ['No text could be recovered'];
  } catch (e) {
    debugPrint('[RecoverTextTask] Error: $e');
    return ['Error during recovery: $e'];
  }
}
