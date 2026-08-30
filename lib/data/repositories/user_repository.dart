import '../datasources/local_data_source.dart';
import '../models/user_profile_model.dart';
import 'i_user_repository.dart';

class UserRepository implements IUserRepository {
  final LocalDataSource _localDataSource;

  const UserRepository(this._localDataSource);

  @override
  Future<UserProfileModel?> getUserProfile() async {
    return _localDataSource.getUserProfile();
  }

  @override
  Future<void> saveUserProfile(UserProfileModel profile) async {
    await _localDataSource.saveUserProfile(profile);
  }
}
