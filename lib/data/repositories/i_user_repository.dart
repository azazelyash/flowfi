import '../models/user_profile_model.dart';

abstract class IUserRepository {
  Future<UserProfileModel?> getUserProfile();
  Future<void> saveUserProfile(UserProfileModel profile);
}
