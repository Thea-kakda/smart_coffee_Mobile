import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coffee_mobile/core/api/api_envelope.dart';
import 'package:smart_coffee_mobile/core/api/api_error.dart';
import 'package:smart_coffee_mobile/core/api/api_exception.dart';

void main() {
  test('success envelope parses typed data and metadata', () {
    final response = ApiResponse<String>.decode(
      '{"success":true,"data":"ready","requestId":"req-1",'
      '"timestamp":"2026-01-02T03:04:05Z"}',
      decodeData: (value) {
        if (value is! String) {
          throw const FormatException('Expected a string.');
        }
        return value;
      },
    );

    expect(response.success, isTrue);
    expect(response.data, 'ready');
    expect(response.requestId, 'req-1');
    expect(response.timestamp?.toUtc(), DateTime.utc(2026, 1, 2, 3, 4, 5));
  });

  test('error envelope parses typed error information', () {
    final response = ApiErrorResponse.fromHttpResponse(
      422,
      '{"success":false,"error":{"code":"VALIDATION_ERROR",'
      '"message":"Invalid input","details":null},'
      '"requestId":"req-2","timestamp":"2026-01-02T03:04:05Z"}',
    );

    expect(response.success, isFalse);
    expect(response.error.code, 'VALIDATION_ERROR');
    expect(response.error.message, 'Invalid input');
    expect(response.requestId, 'req-2');
  });

  test('validation details parse into typed field errors', () {
    final response = ApiErrorResponse.fromHttpResponse(
      422,
      '{"success":false,"error":{"code":"VALIDATION_ERROR",'
      '"message":"Invalid input","details":[{"field":"email",'
      '"code":"required","message":"Required"}]}}',
    );

    final detail = response.error.validationDetails.single;
    expect(detail.field, 'email');
    expect(detail.code, 'required');
    expect(detail.message, 'Required');
  });

  test('bare 401 maps to a typed unauthenticated API error', () {
    final response = ApiErrorResponse.fromHttpResponse(401, '');

    expect(response.statusCode, 401);
    expect(response.error.code, 'UNAUTHENTICATED');
    expect(response.error.message, 'Authentication is required.');
    expect(response.requestId, isNull);
  });

  test('403 remains a forbidden response rather than unauthenticated', () {
    final response = ApiErrorResponse.fromHttpResponse(
      403,
      '{"success":false,"error":{"code":"FORBIDDEN",'
      '"message":"Access is denied.","details":null}}',
    );

    expect(response.statusCode, 403);
    expect(response.error.code, 'FORBIDDEN');
    expect(response.error.code, isNot('UNAUTHENTICATED'));
  });

  test('malformed JSON is mapped to a safe typed exception', () {
    expect(
      () => ApiResponse<String>.decode(
        '{',
        decodeData: (value) => value.toString(),
      ),
      throwsA(
        isA<ApiException>().having(
          (error) => error.kind,
          'kind',
          ApiExceptionKind.malformedResponse,
        ),
      ),
    );
  });

  test('network, timeout, and cancellation have distinct categories', () {
    expect(const ApiException.network().kind, ApiExceptionKind.network);
    expect(const ApiException.timeout().kind, ApiExceptionKind.timeout);
    expect(const ApiException.cancelled().kind, ApiExceptionKind.cancelled);
  });
}
