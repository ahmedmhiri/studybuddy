import 'package:equatable/equatable.dart';

import '../../domain/entities/note.dart';

enum NoteEditorStatus {
  loading,
  ready,
  saving,
  saved,
  deleted,
  failure,
  notFound,
}

class NoteEditorState extends Equatable {
  const NoteEditorState({
    this.status = NoteEditorStatus.ready,
    this.note,
    this.isDirty = false,
    this.titleError,
    this.contentError,
    this.errorMessage,
  });

  final NoteEditorStatus status;

  /// The note being edited; `null` when creating.
  final Note? note;

  /// `true` when title or content differ from what was loaded / saved.
  final bool isDirty;
  final String? titleError;
  final String? contentError;
  final String? errorMessage;

  NoteEditorState copyWith({
    NoteEditorStatus? status,
    Note? note,
    bool? isDirty,
    String? titleError,
    String? contentError,
    String? errorMessage,
  }) => NoteEditorState(
    status: status ?? this.status,
    note: note ?? this.note,
    isDirty: isDirty ?? this.isDirty,
    titleError: titleError,
    contentError: contentError,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [
    status,
    note,
    isDirty,
    titleError,
    contentError,
    errorMessage,
  ];
}
