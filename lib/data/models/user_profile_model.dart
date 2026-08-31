import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';

part 'user_profile_model.freezed.dart';
part 'user_profile_model.g.dart';

@freezed
@HiveType(typeId: 6)
class UserProfileModel with _$UserProfileModel {
  const factory UserProfileModel({
    @HiveField(0) required String username,
    @HiveField(1) String? email,
    @HiveField(2) String? name,
    @HiveField(3) required String avatarSvgPath,
  }) = _UserProfileModel;

  factory UserProfileModel.fromJson(Map<String, dynamic> json) =>
      _$UserProfileModelFromJson(json);
}

extension UserProfileModelX on UserProfileModel {
  String get avatarAsset => avatarSvgPath;
  String get displayName => name ?? username;
}
