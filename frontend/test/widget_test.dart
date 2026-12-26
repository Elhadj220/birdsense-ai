import 'package:birdsense_ai/features/auth/data/auth_repository.dart';
import 'package:birdsense_ai/features/auth/presentation/auth_providers.dart';
import 'package:birdsense_ai/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({required this.loggedIn});
  bool loggedIn;

  @override
  Future<bool> get isLoggedIn async => loggedIn;

  @override
  Future<void> login({required String username, required String password}) async => loggedIn = true;

  @override
  Future<void> logout() async => loggedIn = false;

  @override
  Future<void> register({
    required String username,
    required String email,
    required String password,
  }) async {}
}

Future<void> _pumpApp(WidgetTester tester, {required bool loggedIn}) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(_FakeAuthRepository(loggedIn: loggedIn)),
    ],
    child: const BirdSenseApp(),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sans session, la connexion est demandée', (tester) async {
    await _pumpApp(tester, loggedIn: false);
    expect(find.text('Se connecter'), findsOneWidget);
    await tester.tap(find.text('Se connecter'));
    await tester.pump();
    expect(find.text('Requis'), findsNWidgets(2));
  });

  testWidgets('avec une session, la capture s\'affiche', (tester) async {
    await _pumpApp(tester, loggedIn: true);
    expect(find.text('Se connecter'), findsNothing);
  });
}
