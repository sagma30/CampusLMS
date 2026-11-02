import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';

/// Exception thrown when native document selection or file reading fails.
class DocumentPickerException implements Exception {
  final String message;
  final dynamic cause;

  const DocumentPickerException(this.message, [this.cause]);

  @override
  String toString() => 'DocumentPickerException: $message';
}

/// Represents a document selected by the user via the document picker.
/// Contains genuine file bytes for multipart uploading.
class SelectedDocument {
  final String name;
  final int sizeBytes;
  final String mimeType;
  final List<int> bytes;
  final String? path;

  const SelectedDocument({
    required this.name,
    required this.sizeBytes,
    required this.mimeType,
    required this.bytes,
    this.path,
  });

  /// Validates whether the document's extension is permitted by the system.
  bool get isFormatAllowed => AllowedSubmissionFormat.isExtensionAllowed(name);

  /// Validates whether the document size is within the 20 MB limit.
  bool get isSizeAllowed => AllowedSubmissionFormat.isSizeAllowed(sizeBytes);

  /// True if both format and size are permitted.
  bool get isValid => isFormatAllowed && isSizeAllowed;

  /// Human-readable file size in megabytes.
  String get formattedSize {
    final mb = sizeBytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  /// Human-readable document format label.
  String get formatLabel {
    final format = AllowedSubmissionFormat.fromFileName(name);
    return format?.label ?? 'Document';
  }

  /// Converts this genuine document into a [DemoPickableFile] with resolved bytes
  /// to ensure 100% interoperability with existing models and repositories.
  DemoPickableFile toPickableFile() {
    return DemoPickableFile(
      name: name,
      sizeBytes: sizeBytes,
      mimeType: mimeType,
      bytes: bytes,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SelectedDocument &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          sizeBytes == other.sizeBytes &&
          mimeType == other.mimeType &&
          path == other.path;

  @override
  int get hashCode => Object.hash(name, sizeBytes, mimeType, path);

  @override
  String toString() =>
      'SelectedDocument(name: $name, sizeBytes: $sizeBytes, mimeType: $mimeType, path: $path)';
}

/// Abstract contract for document selection services across mobile, desktop, and web.
abstract class DocumentPickerService {
  /// Launches the native document picker.
  /// Returns a [SelectedDocument] on successful selection, or `null` if the user cancels.
  /// Throws [DocumentPickerException] if file access or reading fails.
  Future<SelectedDocument?> pickDocument({
    List<String>? allowedExtensions,
  });
}

/// Native implementation of [DocumentPickerService] using the `file_picker` package.
class NativeDocumentPickerService implements DocumentPickerService {
  const NativeDocumentPickerService();

  /// Default extensions supported by Campus LMS: PDF, DOCX, PPT, PPTX.
  static const List<String> defaultExtensions = ['pdf', 'docx', 'pptx', 'ppt'];

  @override
  Future<SelectedDocument?> pickDocument({
    List<String>? allowedExtensions,
  }) async {
    final extensions = allowedExtensions ?? defaultExtensions;
    try {
      final platformFile = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: extensions,
      );

      if (platformFile == null) {
        // User cancelled selection
        return null;
      }

      final fileBytes = await platformFile.readAsBytes();

      if (fileBytes.isEmpty) {
        throw DocumentPickerException(
          'Failed to read file contents for "${platformFile.name}". The file may be empty, deleted, or inaccessible.',
        );
      }

      final fileName = platformFile.name;
      final reportedSize = platformFile.lengthSync() ?? await platformFile.length();
      final sizeBytes = (reportedSize != null && reportedSize > 0)
          ? reportedSize
          : fileBytes.length;
      final mimeType = resolveMimeType(fileName);

      return SelectedDocument(
        name: fileName,
        sizeBytes: sizeBytes,
        mimeType: mimeType,
        bytes: fileBytes,
        path: platformFile.path ?? platformFile.uri.toString(),
      );
    } on DocumentPickerException {
      rethrow;
    } catch (e, stackTrace) {
      debugPrint('NativeDocumentPickerService error: $e\n$stackTrace');
      throw DocumentPickerException(
        'An error occurred while opening the file picker: $e',
        e,
      );
    }
  }

  /// Maps file extensions to standard MIME types.
  static String resolveMimeType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.pdf')) {
      return 'application/pdf';
    } else if (lower.endsWith('.docx')) {
      return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    } else if (lower.endsWith('.doc')) {
      return 'application/msword';
    } else if (lower.endsWith('.pptx')) {
      return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
    } else if (lower.endsWith('.ppt')) {
      return 'application/vnd.ms-powerpoint';
    }
    return 'application/octet-stream';
  }
}

/// Configurable mock document picker for tests and offline development.
class MockDocumentPickerService implements DocumentPickerService {
  SelectedDocument? documentToReturn;
  Exception? errorToThrow;
  int pickCallCount = 0;
  List<String>? lastAllowedExtensions;

  MockDocumentPickerService({
    this.documentToReturn,
    this.errorToThrow,
  });

  @override
  Future<SelectedDocument?> pickDocument({
    List<String>? allowedExtensions,
  }) async {
    pickCallCount++;
    lastAllowedExtensions = allowedExtensions;
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return documentToReturn;
  }
}
