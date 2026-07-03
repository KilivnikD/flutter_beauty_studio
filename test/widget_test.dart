import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_beauty_studio/src/app.dart';
import 'package:flutter_beauty_studio/src/core/utils/jwt_utils.dart';
import 'package:flutter_beauty_studio/src/features/auth/auth_screens.dart';

void main() {
  testWidgets('app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: BeautyStudioApp()));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  test('jwt is usable only with role and non-expired exp', () {
    final validToken = _buildJwt({
      'role': 'CLIENT',
      'userId': 7,
      'exp': DateTime.now()
          .toUtc()
          .add(const Duration(hours: 1))
          .millisecondsSinceEpoch ~/
          1000,
    });
    final expiredToken = _buildJwt({
      'role': 'CLIENT',
      'userId': 7,
      'exp': DateTime.now()
          .toUtc()
          .subtract(const Duration(hours: 1))
          .millisecondsSinceEpoch ~/
          1000,
    });
    final tokenWithoutRole = _buildJwt({
      'userId': 7,
      'exp': DateTime.now()
          .toUtc()
          .add(const Duration(hours: 1))
          .millisecondsSinceEpoch ~/
          1000,
    });

    expect(isJwtTokenUsable(validToken), isTrue);
    expect(isJwtTokenUsable(expiredToken), isFalse);
    expect(isJwtTokenUsable(tokenWithoutRole), isFalse);
  });
}

String _buildJwt(Map<String, Object?> payload) {
  const header = {'alg': 'HS256', 'typ': 'JWT'};
  return '${_base64UrlEncode(header)}.${_base64UrlEncode(payload)}.signature';
}

String _base64UrlEncode(Map<String, Object?> value) {
  final encoded = utf8.encode(jsonEncode(value));
  return base64Url.encode(encoded).replaceAll('=', '');
}
