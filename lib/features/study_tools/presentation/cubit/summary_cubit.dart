import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../subjects/domain/entities/note.dart';
import '../../domain/usecases/summarize_note.dart';
import 'summary_state.dart';

class SummaryCubit extends Cubit<SummaryState> {
  SummaryCubit(this._note, this._summarize) : super(_initial(_note));

  final Note _note;
  final SummarizeNote _summarize;

  /// A saved summary is shown immediately (spec F3 AC4).
  static SummaryState _initial(Note note) {
    final summary = note.summary;
    if (summary == null || summary.isEmpty) return const SummaryState();
    final savedAt = note.summaryUpdatedAt;
    return SummaryState(
      status: SummaryStatus.success,
      summary: summary,
      summaryUpdatedAt: savedAt,
      noteChanged: savedAt != null && note.updatedAt.isAfter(savedAt),
    );
  }

  Future<void> generate() async {
    if (state.status == SummaryStatus.loading) return;
    emit(state.copyWith(status: SummaryStatus.loading));
    try {
      final summary = await _summarize(_note);
      if (isClosed) return;
      emit(
        SummaryState(
          status: SummaryStatus.success,
          summary: summary,
          summaryUpdatedAt: DateTime.now(),
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: SummaryStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
