import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Exception thrown when saving or writing a downloaded file to disk/storage fails.
class FileDownloadException implements Exception {
  final String message;
  final dynamic cause;

  const FileDownloadException(this.message, [this.cause]);

  @override
  String toString() => 'FileDownloadException: $message';
}

/// Abstract contract for device file saving and platform storage.
abstract class FileDownloadService {
  /// Saves binary file bytes to device storage or user-selected location.
  /// Returns the file path or URI string if saved, or `null` if the user cancelled the action.
  Future<String?> saveFile({
    required String fileName,
    required List<int> bytes,
    String mimeType = 'application/octet-stream',
  });

  /// Sanitizes filenames by stripping dangerous path traversal and special characters.
  static String sanitizeFileName(
    String fileName, {
    String fallback = 'downloaded_document.bin',
  }) {
    // Extract base name if any path separators were present
    var clean = fileName.split(RegExp(r'[/\\]')).last.trim();
    // Strip illegal file system characters: / \ : * ? " < > | and control characters
    var sanitized = clean.replaceAll(RegExp(r'[/\\:*?"<>|\x00-\x1F]'), '_').trim();
    // Strip leading/trailing dots, spaces, and underscores
    sanitized = sanitized.replaceAll(RegExp(r'^[. _]+|[. _]+$'), '');
    if (sanitized.isEmpty || sanitized.replaceAll(RegExp(r'[._ -]'), '').isEmpty) {
      return fallback;
    }
    return sanitized;
  }
}

/// Default platform implementation using `FilePicker.saveFile`
/// which leverages native Storage Access Framework on Android (zero broad storage permissions)
/// and native Save File Dialogs on Desktop/Web.
class PlatformFileDownloadService implements FileDownloadService {
  const PlatformFileDownloadService();

  @override
  Future<String?> saveFile({
    required String fileName,
    required List<int> bytes,
    String mimeType = 'application/octet-stream',
  }) async {
    final sanitized = FileDownloadService.sanitizeFileName(fileName);
    final Uint8List uint8Bytes =
        bytes is Uint8List ? bytes : Uint8List.fromList(bytes);

    try {
      final uri = await FilePicker.saveFile(
        dialogTitle: 'Save File',
        fileName: sanitized,
        bytes: uint8Bytes,
        mimeType: mimeType,
      );

      return uri?.toString();
    } catch (e) {
      throw FileDownloadException('Failed to save file to device: ${e.toString()}', e);
    }
  }
}

/// In-memory mock download service for automated tests without native platform plugins.
class MockFileDownloadService implements FileDownloadService {
  final bool shouldFail;
  final bool shouldCancel;
  final String? customSavedPath;
  final List<Map<String, dynamic>> savedFilesLog;

  MockFileDownloadService({
    this.shouldFail = false,
    this.shouldCancel = false,
    this.customSavedPath,
    List<Map<String, dynamic>>? savedFilesLog,
  }) : savedFilesLog = savedFilesLog ?? [];

  @override
  Future<String?> saveFile({
    required String fileName,
    required List<int> bytes,
    String mimeType = 'application/octet-stream',
  }) async {
    if (shouldFail) {
      throw const FileDownloadException('Simulated storage save failure.');
    }
    if (shouldCancel) {
      return null;
    }
    final sanitized = FileDownloadService.sanitizeFileName(fileName);
    final path = customSavedPath ?? '/downloads/$sanitized';
    savedFilesLog.add({
      'fileName': fileName,
      'sanitized': sanitized,
      'bytes': bytes,
      'mimeType': mimeType,
      'path': path,
    });
    return path;
  }
}
