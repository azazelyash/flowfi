import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_assets.dart';
import '../data/datasources/local_data_source.dart';
import '../data/models/user_profile_model.dart';
import '../data/repositories/i_user_repository.dart';
import '../data/repositories/user_repository.dart';

final userRepositoryProvider = Provider<IUserRepository>((ref) {
  return UserRepository(const LocalDataSource());
});

final usernameAdjectives = ['Cyber', 'Mint', 'Flow', 'Neon', 'Obsidian', 'Quantum', 'Velvet', 'Crypto'];
final usernameNouns = ['Saver', 'Master', 'Ninja', 'Trader', 'Wizard', 'Tracker', 'Vault', 'Pulse'];

class ProfileController extends StateNotifier<UserProfileModel> {
  final IUserRepository _repository;

  ProfileController(this._repository)
      : super(UserProfileModel(username: 'FlowUser', avatarSvgPath: AppAssets.avatars[0])) {
    initProfile();
  }

  Future<void> initProfile() async {
    final existing = await _repository.getUserProfile();
    if (existing != null) {
      state = existing;
    } else {
      await regenerateProfile();
    }
  }

  Future<void> regenerateProfile() async {
    final random = Random();
    final adj = usernameAdjectives[random.nextInt(usernameAdjectives.length)];
    final noun = usernameNouns[random.nextInt(usernameNouns.length)];
    final num = random.nextInt(99) + 1;
    final randomUsername = '$adj${noun}_$num';
    final randomAvatar = AppAssets.avatars[random.nextInt(AppAssets.avatars.length)];

    final generated = UserProfileModel(
      username: randomUsername,
      avatarSvgPath: randomAvatar,
    );

    await _repository.saveUserProfile(generated);
    state = generated;
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? username,
    String? avatarSvgPath,
  }) async {
    final updated = state.copyWith(
      name: name ?? state.name,
      email: email ?? state.email,
      username: username ?? state.username,
      avatarSvgPath: avatarSvgPath ?? state.avatarSvgPath,
    );

    await _repository.saveUserProfile(updated);
    state = updated;
  }
}

final profileControllerProvider =
    StateNotifierProvider<ProfileController, UserProfileModel>((ref) {
  final repo = ref.watch(userRepositoryProvider);
  return ProfileController(repo);
});
