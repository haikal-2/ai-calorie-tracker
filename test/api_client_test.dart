import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ai_calorie_tracker/services/api_client.dart';

void main() {
  group('ApiClient', () {
    test('rejects non-HTTPS base URL', () async {
      final client = ApiClient(
        baseUrlOverride: 'http://insecure.example.com',
        httpClient: MockClient((_) async => http.Response('{}', 200)),
        tokenProvider: ({bool forceRefresh = false}) async => 'token',
      );

      expect(
        () => client.getFoodLogs(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('HTTPS'),
          ),
        ),
      );
    });

    test('retries once with forceRefresh token on 401', () async {
      int calls = 0;
      bool refreshed = false;

      final mockHttp = MockClient((request) async {
        calls++;
        if (calls == 1) {
          return http.Response(
            jsonEncode({'success': false, 'message': 'Token kedaluwarsa'}),
            401,
          );
        }
        return http.Response(
          jsonEncode({'success': true, 'data': []}),
          200,
        );
      });

      final client = ApiClient(
        baseUrlOverride: 'https://api.example.com',
        httpClient: mockHttp,
        tokenProvider: ({bool forceRefresh = false}) async {
          if (forceRefresh) refreshed = true;
          return forceRefresh ? 'fresh-token' : 'stale-token';
        },
      );

      final logs = await client.getFoodLogs();
      expect(logs, isEmpty);
      expect(calls, 2);
      expect(refreshed, isTrue);
    });

    test('marks ApiException.isUnauthorized when retry also returns 401', () async {
      final client = ApiClient(
        baseUrlOverride: 'https://api.example.com',
        httpClient: MockClient(
          (_) async => http.Response(
            jsonEncode({'success': false, 'message': 'Unauthorized'}),
            401,
          ),
        ),
        tokenProvider: ({bool forceRefresh = false}) async => 'expired',
      );

      expect(
        () => client.getFoodLogs(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.isUnauthorized,
            'isUnauthorized',
            isTrue,
          ),
        ),
      );
    });
  });
}
