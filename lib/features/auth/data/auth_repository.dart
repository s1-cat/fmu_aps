import '../domain/user_entity.dart';

class AuthRepository {
  Future<UserEntity?> login(String username, String password) async {
    // Placeholder implementation
    return UserEntity(id: '1', name: 'Test User');
  }
}
