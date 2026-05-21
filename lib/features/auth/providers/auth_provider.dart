import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../repository/auth_repository.dart';
part 'auth_provider.g.dart';

class Token {
  final String token;
  final String type;

  Token({required this.token, required this.type});
}

@riverpod
class AuthNotifier extends _$AuthNotifier  {
  final _repo = AuthRepository();

  @override
  Future<Token?> build() async {
    return null;
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
        () async {
          final token = await _repo.login(email, password);
          return Token(token: "test-token", type: 'bearer');
        }
    );
  }

}