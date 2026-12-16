import 'dart:io' show Directory, FileSystemEntity, File;
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../config/premium_theme.dart';
import '../utils/platform_helper.dart';

Future<String> _getDefaultPickDirectory() async {
  if (kIsWeb) {
    return '/';
  }
  try {
    final downloadsDir = await getDownloadsDirectory();
    if (downloadsDir != null && await downloadsDir.exists()) {
      return downloadsDir.path;
    }
  } catch (e) {
    developer.log('Error getting downloads directory', error: e);
  }
  try {
    final homeDir = const String.fromEnvironment('HOME', defaultValue: '/home');
    if (homeDir.isNotEmpty && await Directory(homeDir).exists()) {
      return homeDir;
    }
  } catch (e) {
    developer.log('Error accessing home directory', error: e);
  }
  return '/home';
}

Future<String?> showInAppFilePicker(
  BuildContext context, {
  String? initialDirectory,
  List<String>? allowedExtensions,
}) async {
  final dir = initialDirectory ?? await _getDefaultPickDirectory();
  if (!context.mounted) return null;
  final res = await showDialog<List<String>>(
    context: context,
    builder: (ctx) => _InAppFilePickerDialog(
      initialDir: dir,
      allowedExtensions: allowedExtensions ?? const [],
      allowMultiple: false,
    ),
  );
  return (res == null || res.isEmpty) ? null : res.first;
}

Future<List<String>?> showInAppFilePickerMultiple(
  BuildContext context, {
  String? initialDirectory,
  List<String>? allowedExtensions,
}) async {
  final dir = initialDirectory ?? await _getDefaultPickDirectory();
  if (!context.mounted) return null;
  return showDialog<List<String>>(
    context: context,
    builder: (ctx) => _InAppFilePickerDialog(
      initialDir: dir,
      allowedExtensions: allowedExtensions ?? const [],
      allowMultiple: true,
    ),
  );
}

class _InAppFilePickerDialog extends StatefulWidget {
  final String initialDir;
  final List<String> allowedExtensions;
  final bool allowMultiple;
  const _InAppFilePickerDialog({
    required this.initialDir,
    required this.allowedExtensions,
    required this.allowMultiple,
  });
  @override
  State<_InAppFilePickerDialog> createState() => _InAppFilePickerDialogState();
}

class _PickedDirEntry {
  final FileSystemEntity entity;
  final String name;
  final bool isDirectory;
  final String sizeLabel;

  const _PickedDirEntry({
    required this.entity,
    required this.name,
    required this.isDirectory,
    required this.sizeLabel,
  });
}

class _InAppFilePickerDialogState extends State<_InAppFilePickerDialog> {
  late String currentDir;
  List<_PickedDirEntry> entries = [];
  bool loading = false;
  final Set<String> _selected = {};
  @override
  void initState() {
    super.initState();
    currentDir = widget.initialDir;
    _ensurePermissionsAndRead();
  }

  Future<void> _ensurePermissionsAndRead() async {
    if (!kIsWeb && PlatformHelper.isAndroid) {
      final status = await Permission.storage.request();
      if (!status.isGranted) {}
    }
    if (!mounted) return;
    await _readDir();
  }

  Future<void> _readDir() async {
    if (!mounted) return;
    setState(() => loading = true);
    try {
      final dir = Directory(currentDir);
      final list = await dir.exists()
          ? await dir.list().toList()
          : <FileSystemEntity>[];
      final filtered = list.where((e) => e is Directory || _fileAllowed(e.path)).toList();
      filtered.sort((a, b) {
        final aIsDir = a is Directory ? 0 : 1;
        final bIsDir = b is Directory ? 0 : 1;
        if (aIsDir != bIsDir) return aIsDir - bIsDir;
        return a.path.toLowerCase().compareTo(b.path.toLowerCase());
      });
      final resolved = await Future.wait(
        filtered.map((e) async {
          final isDir = e is Directory;
          var sizeLabel = '';
          if (!isDir) {
            try {
              final stat = await e.stat();
              sizeLabel = '${(stat.size / 1024).toStringAsFixed(1)} KB';
            } catch (_) {}
          }
          return _PickedDirEntry(
            entity: e,
            name: p.basename(e.path),
            isDirectory: isDir,
            sizeLabel: sizeLabel,
          );
        }),
      );
      if (!mounted) return;
      setState(() {
        entries = resolved;
      });
    } catch (e) {
      developer.log('Error reading directory', error: e);
      if (mounted) {
        setState(() => entries = []);
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  void _goUp() {
    final parent = p.dirname(currentDir);
    if (parent != currentDir) {
      setState(() => currentDir = parent);
      _readDir();
    }
  }

  bool _fileAllowed(String path) {
    if (widget.allowedExtensions.isEmpty) return true;
    final ext = p.extension(path).replaceFirst('.', '').toLowerCase();
    return widget.allowedExtensions.map((e) => e.toLowerCase()).contains(ext);
  }

  Future<void> _enterPath() async {
    final controller = TextEditingController(text: currentDir);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enter path'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: '/path/to/file.pdf'),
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
    if (ok == true) {
      final pth = controller.text.trim();
      if (pth.isEmpty) return;
      final f = File(pth);
      if (await f.exists()) {
        if (!mounted) return;
        Navigator.of(context).pop([f.path]);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('File not found')));
      }
    }
  }

  Future<void> _useGallery() async {
    try {
      PermissionStatus photosStatus = PermissionStatus.denied;
      if (PlatformHelper.isAndroid) {
        photosStatus = await Permission.photos.request();
      } else if (PlatformHelper.isIOS) {
        photosStatus = await Permission.photos.request();
      }
      if (!mounted) return;
      if (!photosStatus.isGranted && !photosStatus.isLimited) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Permission denied. Please grant permission in settings.',
            ),
            duration: Duration(seconds: 3),
          ),
        );
        return;
      }
      final picker = ImagePicker();
      if (widget.allowMultiple) {
        final picked = await picker.pickMultiImage();
        if (picked.isNotEmpty && mounted) {
          Navigator.of(context).pop(picked.map((e) => e.path).toList());
        }
      } else {
        final picked = await picker.pickImage(source: ImageSource.gallery);
        if (!mounted) return;
        if (picked != null) Navigator.of(context).pop([picked.path]);
      }
    } catch (e) {
      developer.log('Gallery pick failed', error: e);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gallery pick failed: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isMobile =
        !kIsWeb && (PlatformHelper.isAndroid || PlatformHelper.isIOS);
    final width = isMobile ? MediaQuery.of(context).size.width * 0.95 : 700.0;
    final height = isMobile ? MediaQuery.of(context).size.height * 0.7 : 420.0;
    return AlertDialog(
      backgroundColor: colors.surface,
      title: Row(
        children: [
          Expanded(
            child: Text(
              widget.allowMultiple ? 'Select files' : 'Select file',
              style: TextStyle(color: colors.textPrimary),
            ),
          ),
          IconButton(
            icon: Icon(Icons.arrow_upward, color: colors.textSecondary),
            onPressed: _goUp,
          ),
          IconButton(
            icon: Icon(Icons.edit, color: colors.textSecondary),
            onPressed: _enterPath,
          ),
        ],
      ),
      content: SizedBox(
        width: width,
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
              decoration: BoxDecoration(
                color: colors.surfaceSecondary,
                borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
                border: Border.all(color: colors.divider),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      currentDir,
                      style: TextStyle(fontSize: 12, color: colors.textSecondary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (!kIsWeb &&
                      (PlatformHelper.isAndroid || PlatformHelper.isIOS))
                    TextButton.icon(
                      onPressed: _useGallery,
                      icon: const Icon(Icons.photo),
                      label: const Text('Gallery'),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : entries.isEmpty
                  ? Center(
                      child: Text(
                        'No files or permission denied in $currentDir',
                        style: TextStyle(color: colors.textSecondary),
                      ),
                    )
                  : ListView.builder(
                      itemCount: entries.length,
                      itemBuilder: (ctx, i) {
                        final entry = entries[i];
                        final path = entry.entity.path;
                        if (entry.isDirectory) {
                          return ListTile(
                            leading: Icon(Icons.folder, color: colors.accent),
                            title: Text(
                              entry.name,
                              style: TextStyle(color: colors.textPrimary),
                            ),
                            onTap: () {
                              setState(() => currentDir = path);
                              _readDir();
                            },
                          );
                        }
                        final selected = _selected.contains(path);
                        return ListTile(
                          leading: widget.allowMultiple
                              ? Checkbox(
                                  value: selected,
                                  onChanged: (v) => setState(
                                    () => v == true
                                        ? _selected.add(path)
                                        : _selected.remove(path),
                                  ),
                                )
                              : Icon(
                                  Icons.insert_drive_file,
                                  color: colors.textSecondary,
                                ),
                          title: Text(
                            entry.name,
                            style: TextStyle(color: colors.textPrimary),
                          ),
                          subtitle: entry.sizeLabel.isEmpty
                              ? null
                              : Text(
                                  entry.sizeLabel,
                                  style: TextStyle(color: colors.textTertiary),
                                ),
                          onTap: () {
                            if (widget.allowMultiple) {
                              setState(() {
                                if (selected) {
                                  _selected.remove(path);
                                } else {
                                  _selected.add(path);
                                }
                              });
                            } else {
                              Navigator.of(context).pop([path]);
                            }
                          },
                        );
                      },
                    ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(null),
                  child: const Text('Cancel'),
                ),
                if (widget.allowMultiple)
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: ElevatedButton(
                      onPressed: _selected.isEmpty
                          ? null
                          : () => Navigator.of(context).pop(_selected.toList()),
                      child: Text('Select ${_selected.length}'),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
