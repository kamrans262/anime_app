import 'package:anime_app/core/network/api_gateway.dart';
import 'package:anime_app/core/theme/app_theme.dart';
import 'package:anime_app/features/auth/application/auth_controller.dart';
import 'package:anime_app/features/auth/domain/member.dart';
import 'package:anime_app/features/auth/presentation/sign_in_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class GuestAuth extends AuthController {
  @override
  Future<MemberSession?> build() async => null;
}

void main() {
  testWidgets(
    'recovery uses real repository contract and neutral confirmation',
    (tester) async {
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1/'));
      addTearDown(dio.close);
      final calls = <RequestOptions>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            calls.add(request);
            handler.resolve(
              Response(
                requestOptions: request,
                data: {'message': 'If eligible, a reset link will be sent.'},
                statusCode: 200,
              ),
            );
          },
        ),
      );
      final container = ProviderContainer(
        overrides: [
          authProvider.overrideWith(GuestAuth.new),
          apiGatewayProvider.overrideWithValue(ApiGateway(dio)),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.dark,
            home: const SignInScreen(returnTo: '/home'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Forgot password?'));
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'member@example.com');
      await tester.tap(find.text('Send reset link'));
      await tester.pumpAndSettle();
      expect(calls.single.path, 'auth/forgot-password');
      expect(calls.single.data, {'email': 'member@example.com'});
      expect(find.textContaining('If eligible'), findsOneWidget);
      await tester.tap(find.text('Back to sign in'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Create account'));
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNWidgets(4));
      expect(tester.takeException(), isNull);
    },
  );
}
