import '../data/models/profile_model.dart';

abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final ProfileModel profile;
  final List<TopicProgressModel> topics;
  final String? message;

  ProfileLoaded({
    required this.profile,
    required this.topics,
    this.message,
  });
}

class ProfileError extends ProfileState {
  final String message;
  ProfileError(this.message);
}