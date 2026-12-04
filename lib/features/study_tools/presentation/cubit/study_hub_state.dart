import 'package:equatable/equatable.dart';

import '../../../subjects/domain/entities/note.dart';

enum StudyHubStatus { loading, ready, notFound, failure }

class StudyHubState extends Equatable {
  const StudyHubState({
    this.status = StudyHubStatus.loading,
    this.note,
    this.errorMessage,
  });

  final StudyHubStatus status;
  final Note? note;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, note, errorMessage];
}
