import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/database/db_helper.dart';
import '../data/models/profile_model.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileInitial());

  Future<void> loadProfile() async {
    emit(ProfileLoading());
    try {
      final db = await DBHelper.instance.getDatabase();
      final profileRows = await db.query('user_profile', orderBy: 'id ASC');
      if (profileRows.isEmpty) {
        emit(ProfileError('No user profile found.'));
        return;
      }

      final topicRows = await db.query('topic_progress', orderBy: 'id ASC');
      emit(ProfileLoaded(
        profile: ProfileModel.fromMap(profileRows.first),
        topics: topicRows.map(TopicProgressModel.fromMap).toList(),
      ));
    } catch (e) {
      emit(ProfileError('Failed to load profile: $e'));
    }
  }

  Future<void> updateProfile(ProfileModel updated) async {
    final current = state;
    final topics =
        current is ProfileLoaded ? current.topics : <TopicProgressModel>[];

    emit(ProfileLoading());
    try {
      final db = await DBHelper.instance.getDatabase();
      await db.update(
        'user_profile',
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [updated.id],
      );
      emit(ProfileLoaded(
        profile: updated,
        topics: topics,
        message: 'Profile updated successfully.',
      ));
    } catch (e) {
      emit(ProfileError('Failed to update profile: $e'));
    }
  }
}