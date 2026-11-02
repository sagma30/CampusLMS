import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/core/services/file_download_service.dart';

void main() {
  group('FileDownloadService.sanitizeFileName', () {
    test('cleans path traversal characters', () {
      final sanitized = FileDownloadService.sanitizeFileName('../../etc/passwd/test.pdf');
      expect(sanitized, isNot(contains('/')));
      expect(sanitized, isNot(contains('..')));
      expect(sanitized, endsWith('test.pdf'));
    });

    test('replaces invalid filesystem characters with underscores', () {
      final sanitized = FileDownloadService.sanitizeFileName('report:final*v1?"test"<file>|done.docx');
      expect(sanitized, equals('report_final_v1__test__file__done.docx'));
    });

    test('trims leading and trailing dots and whitespace', () {
      final sanitized = FileDownloadService.sanitizeFileName('   ..my_submission.pdf..  ');
      expect(sanitized, equals('my_submission.pdf'));
    });

    test('falls back to safe default if input is empty or invalid', () {
      expect(FileDownloadService.sanitizeFileName(''), equals('downloaded_document.bin'));
      expect(FileDownloadService.sanitizeFileName('   '), equals('downloaded_document.bin'));
      expect(FileDownloadService.sanitizeFileName('???:::***'), equals('downloaded_document.bin'));
    });

    test('preserves legitimate filenames', () {
      expect(
        FileDownloadService.sanitizeFileName('Assignment_1_Architecture_Final.pdf'),
        equals('Assignment_1_Architecture_Final.pdf'),
      );
      expect(
        FileDownloadService.sanitizeFileName('Presentation-slides-v2.pptx'),
        equals('Presentation-slides-v2.pptx'),
      );
    });
  });

  group('MockFileDownloadService', () {
    test('records save calls and returns saved path', () async {
      final service = MockFileDownloadService(customSavedPath: '/storage/downloads/test.pdf');
      final bytes = Uint8List.fromList([1, 2, 3, 4]);

      final result = await service.saveFile(
        fileName: 'test.pdf',
        bytes: bytes,
        mimeType: 'application/pdf',
      );

      expect(result, equals('/storage/downloads/test.pdf'));
      expect(service.savedFilesLog.length, equals(1));
      expect(service.savedFilesLog.first['fileName'], equals('test.pdf'));
      expect(service.savedFilesLog.first['bytes'], equals(bytes));
      expect(service.savedFilesLog.first['mimeType'], equals('application/pdf'));
    });

    test('returns null when user cancels file picker dialog', () async {
      final service = MockFileDownloadService(shouldCancel: true);
      final result = await service.saveFile(
        fileName: 'test.pdf',
        bytes: [1, 2, 3],
      );

      expect(result, isNull);
      expect(service.savedFilesLog.isEmpty, isTrue);
    });

    test('throws FileDownloadException when shouldFail is true', () async {
      final service = MockFileDownloadService(shouldFail: true);

      expect(
        () => service.saveFile(
          fileName: 'error.pdf',
          bytes: [1, 2],
        ),
        throwsA(isA<FileDownloadException>()),
      );
    });
  });
}
