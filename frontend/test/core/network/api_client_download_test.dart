import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('ApiClient.parseFilenameFromContentDisposition', () {
    test('parses double-quoted filename', () {
      const header = 'attachment; filename="student_lab_report.pdf"';
      expect(
        ApiClient.parseFilenameFromContentDisposition(header),
        equals('student_lab_report.pdf'),
      );
    });

    test('parses unquoted filename', () {
      const header = 'attachment; filename=assignment_spec.docx';
      expect(
        ApiClient.parseFilenameFromContentDisposition(header),
        equals('assignment_spec.docx'),
      );
    });

    test('parses URL-encoded UTF-8 filename parameter', () {
      const header = "attachment; filename*=UTF-8''Final%20Exam%20Schedule.pdf";
      expect(
        ApiClient.parseFilenameFromContentDisposition(header),
        equals('Final Exam Schedule.pdf'),
      );
    });

    test('returns null for null, empty or missing filename', () {
      expect(ApiClient.parseFilenameFromContentDisposition(null), isNull);
      expect(ApiClient.parseFilenameFromContentDisposition(''), isNull);
      expect(ApiClient.parseFilenameFromContentDisposition('inline'), isNull);
      expect(ApiClient.parseFilenameFromContentDisposition('attachment'), isNull);
    });
  });

  group('ApiClient.getBinary HTTP execution', () {
    test('successfully retrieves binary bytes and headers on 200 OK', () async {
      final mockBytes = utf8.encode('%PDF-1.4 Mock Binary Stream Data');
      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, equals('/api/test/download'));
        expect(request.headers['Accept'], equals('*/*'));
        expect(request.headers['Authorization'], equals('Bearer test-token-123'));

        return http.Response.bytes(
          mockBytes,
          200,
          headers: {
            'content-type': 'application/pdf',
            'content-disposition': 'attachment; filename="downloaded_doc.pdf"',
          },
        );
      });

      final apiClient = ApiClient(
        baseUrl: 'http://localhost:8080/api',
        client: mockClient,
      );

      final result = await apiClient.getBinary(
        '/test/download',
        headers: {'Authorization': 'Bearer test-token-123'},
      );

      expect(result.bytes, equals(mockBytes));
      expect(result.fileName, equals('downloaded_doc.pdf'));
      expect(result.contentType, equals('application/pdf'));
      expect(result.contentLength, equals(mockBytes.length));
    });

    test('throws InvalidCredentialsException on 401 Unauthorized', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'Session expired'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(
        baseUrl: 'http://localhost:8080/api',
        client: mockClient,
      );

      expect(
        () => apiClient.getBinary('/test/download'),
        throwsA(isA<InvalidCredentialsException>()),
      );
    });

    test('throws AccountDeactivatedException on 403 Forbidden', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'Access forbidden'}),
          403,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(
        baseUrl: 'http://localhost:8080/api',
        client: mockClient,
      );

      expect(
        () => apiClient.getBinary('/test/download'),
        throwsA(isA<AccountDeactivatedException>()),
      );
    });

    test('throws NotFoundException on 404 Not Found', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'Attachment not found'}),
          404,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(
        baseUrl: 'http://localhost:8080/api',
        client: mockClient,
      );

      expect(
        () => apiClient.getBinary('/test/download'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('throws ServerException on 500 Server Error', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'Internal storage failure'}),
          500,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(
        baseUrl: 'http://localhost:8080/api',
        client: mockClient,
      );

      expect(
        () => apiClient.getBinary('/test/download'),
        throwsA(isA<ServerException>()),
      );
    });
  });
}
