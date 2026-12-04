import 'package:equatable/equatable.dart';

import '../../domain/entities/subject.dart';

enum SubjectsStatus { loading, success, failure }

class SubjectsState extends Equatable {
  const SubjectsState({
    this.status = SubjectsStatus.loading,
    this.subjects = const [],
    this.errorMessage,
    this.actionError,
  });

  final SubjectsStatus status;
  final List<Subject> subjects;

  /// Set when the live stream fails (full-screen error with retry).
  final String? errorMessage;

  /// Set when a create / rename / delete fails (snackbar).
  final String? actionError;

  SubjectsState copyWith({
    SubjectsStatus? status,
    List<Subject>? subjects,
    String? errorMessage,
    String? actionError,
  }) => SubjectsState(
    status: status ?? this.status,
    subjects: subjects ?? this.subjects,
    errorMessage: errorMessage,
    actionError: actionError,
  );

  @override
  List<Object?> get props => [status, subjects, errorMessage, actionError];
}
