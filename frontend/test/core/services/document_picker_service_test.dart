import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/core/services/document_picker_service.dart';

void main() {
  group('SelectedDocument Model Tests', () {
    test('Identifies valid PDF, DOCX, PPT, and PPTX formats correctly', () {
      final pdfDoc = SelectedDocument(
        name: 'Report.pdf',
        sizeBytes: 1024 * 1024,
        mimeType: 'application/pdf',
        bytes: utf8.encode('%PDF-1.4 test'),
      );
      expect(pdfDoc.isFormatAllowed, isTrue);
      expect(pdfDoc.formatLabel, equals('PDF Document'));
      expect(pdfDoc.formattedSize, equals('1.0 MB'));
      expect(pdfDoc.isValid, isTrue);

      final docxDoc = SelectedDocument(
        name: 'Thesis.docx',
        sizeBytes: 2 * 1024 * 1024,
        mimeType: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        bytes: utf8.encode('PK docx test'),
      );
      expect(docxDoc.isFormatAllowed, isTrue);
      expect(docxDoc.formatLabel, equals('Word Document (DOCX)'));
      expect(docxDoc.isValid, isTrue);

      final pptxDoc = SelectedDocument(
        name: 'Slides.pptx',
        sizeBytes: 5 * 1024 * 1024,
        mimeType: 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
        bytes: utf8.encode('PK pptx test'),
      );
      expect(pptxDoc.isFormatAllowed, isTrue);
      expect(pptxDoc.formatLabel, equals('PowerPoint (PPTX)'));
      expect(pptxDoc.isValid, isTrue);

      final pptDoc = SelectedDocument(
        name: 'LegacySlides.ppt',
        sizeBytes: 4 * 1024 * 1024,
        mimeType: 'application/vnd.ms-powerpoint',
        bytes: utf8.encode('PPT test'),
      );
      expect(pptDoc.isFormatAllowed, isTrue);
      expect(pptDoc.formatLabel, equals('PowerPoint (PPT)'));
      expect(pptDoc.isValid, isTrue);
    });

    test('Rejects unsupported formats such as .zip, .exe, and legacy .doc', () {
      final zipDoc = SelectedDocument(
        name: 'Archive.zip',
        sizeBytes: 1024 * 1024,
        mimeType: 'application/zip',
        bytes: utf8.encode('PK zip test'),
      );
      expect(zipDoc.isFormatAllowed, isFalse);
      expect(zipDoc.isValid, isFalse);

      final exeDoc = SelectedDocument(
        name: 'Trojan.exe',
        sizeBytes: 512,
        mimeType: 'application/octet-stream',
        bytes: utf8.encode('MZ exe test'),
      );
      expect(exeDoc.isFormatAllowed, isFalse);
      expect(exeDoc.isValid, isFalse);

      final legacyDoc = SelectedDocument(
        name: 'OldWord.doc',
        sizeBytes: 1024 * 1024,
        mimeType: 'application/msword',
        bytes: utf8.encode('doc test'),
      );
      expect(legacyDoc.isFormatAllowed, isFalse);
      expect(legacyDoc.isValid, isFalse);
    });

    test('Validates file size limit of 20 MB accurately', () {
      const limit = 20 * 1024 * 1024; // 20,971,520 bytes

      final exactlyAtLimit = SelectedDocument(
        name: 'MaxAllowed.pdf',
        sizeBytes: limit,
        mimeType: 'application/pdf',
        bytes: const [1, 2, 3],
      );
      expect(exactlyAtLimit.isSizeAllowed, isTrue);
      expect(exactlyAtLimit.isValid, isTrue);

      final oneByteOverLimit = SelectedDocument(
        name: 'TooLarge.pdf',
        sizeBytes: limit + 1,
        mimeType: 'application/pdf',
        bytes: const [1, 2, 3],
      );
      expect(oneByteOverLimit.isSizeAllowed, isFalse);
      expect(oneByteOverLimit.isValid, isFalse);
      expect(oneByteOverLimit.formattedSize, equals('20.0 MB'));

      final zeroBytes = SelectedDocument(
        name: 'Empty.pdf',
        sizeBytes: 0,
        mimeType: 'application/pdf',
        bytes: const [],
      );
      expect(zeroBytes.isSizeAllowed, isFalse);
      expect(zeroBytes.isValid, isFalse);
    });

    test('toPickableFile transfers genuine file bytes and properties intact', () {
      final testBytes = utf8.encode('GENUINE_STUDENT_ASSIGNMENT_SUBMISSION_CONTENT_12345');
      final doc = SelectedDocument(
        name: 'AssignmentFinal.pdf',
        sizeBytes: testBytes.length,
        mimeType: 'application/pdf',
        bytes: testBytes,
        path: '/storage/emulated/0/Download/AssignmentFinal.pdf',
      );

      final pickable = doc.toPickableFile();
      expect(pickable.name, equals('AssignmentFinal.pdf'));
      expect(pickable.sizeBytes, equals(testBytes.length));
      expect(pickable.mimeType, equals('application/pdf'));
      expect(pickable.resolvedBytes, equals(testBytes));
      expect(pickable.isValid, isTrue);
    });
  });

  group('NativeDocumentPickerService MIME Resolution', () {
    test('Resolves known document extensions to standard MIME types', () {
      expect(NativeDocumentPickerService.resolveMimeType('test.pdf'), equals('application/pdf'));
      expect(
        NativeDocumentPickerService.resolveMimeType('test.docx'),
        equals('application/vnd.openxmlformats-officedocument.wordprocessingml.document'),
      );
      expect(
        NativeDocumentPickerService.resolveMimeType('test.pptx'),
        equals('application/vnd.openxmlformats-officedocument.presentationml.presentation'),
      );
      expect(NativeDocumentPickerService.resolveMimeType('test.ppt'), equals('application/vnd.ms-powerpoint'));
      expect(NativeDocumentPickerService.resolveMimeType('test.doc'), equals('application/msword'));
      expect(NativeDocumentPickerService.resolveMimeType('test.xyz'), equals('application/octet-stream'));
    });
  });

  group('MockDocumentPickerService Tests', () {
    test('Returns selected document and tracks invocations', () async {
      final expectedDoc = SelectedDocument(
        name: 'Mock.pdf',
        sizeBytes: 500,
        mimeType: 'application/pdf',
        bytes: const [10, 20, 30],
      );
      final mock = MockDocumentPickerService(documentToReturn: expectedDoc);

      final result = await mock.pickDocument(allowedExtensions: ['pdf']);
      expect(result, equals(expectedDoc));
      expect(mock.pickCallCount, equals(1));
      expect(mock.lastAllowedExtensions, equals(['pdf']));
    });

    test('Returns null when user cancels selection', () async {
      final mock = MockDocumentPickerService(documentToReturn: null);

      final result = await mock.pickDocument();
      expect(result, isNull);
      expect(mock.pickCallCount, equals(1));
    });

    test('Throws DocumentPickerException when simulated error occurs', () async {
      final mock = MockDocumentPickerService(
        errorToThrow: const DocumentPickerException('Device storage inaccessible'),
      );

      expect(
        () => mock.pickDocument(),
        throwsA(isA<DocumentPickerException>()),
      );
      expect(mock.pickCallCount, equals(1));
    });
  });
}
