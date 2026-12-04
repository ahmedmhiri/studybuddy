import 'package:equatable/equatable.dart';

enum SummaryStatus { idle, loading, success, failure }

class SummaryState extends Equatable {
  const SummaryState({
    this.status = SummaryStatus.idle,
    this.summary,
    this.summaryUpdatedAt,
    this.noteChanged = false,
    this.errorMessage,
  });

  final SummaryStatus status;
  final String? summary;
  final DateTime? summaryUpdatedAt;

  /// The note was edited after the summary was made (spec F3 AC5).
  final bool noteChanged;
  final String? errorMessage;

  SummaryState copyWith({
    SummaryStatus? status,
    String? summary,
    DateTime? summaryUpdatedAt,
    bool? noteChanged,
    String? errorMessage,
  }) => SummaryState(
    status: status ?? this.status,
    summary: summary ?? this.summary,
    summaryUpdatedAt: summaryUpdatedAt ?? this.summaryUpdatedAt,
    noteChanged: noteChanged ?? this.noteChanged,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [
    status,
    summary,
    summaryUpdatedAt,
    noteChanged,
    errorMessage,
  ];
}
