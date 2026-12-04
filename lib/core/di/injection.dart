import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/register.dart';
import '../../features/auth/domain/usecases/send_password_reset.dart';
import '../../features/auth/domain/usecases/sign_in.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/domain/usecases/update_display_name.dart';
import '../../features/auth/domain/usecases/watch_auth_state.dart';
import '../../features/auth/presentation/cubit/forgot_password_cubit.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../../features/auth/presentation/cubit/profile_cubit.dart';
import '../../features/auth/presentation/cubit/register_cubit.dart';
import '../../features/study_tools/data/repositories/study_ai_repository_impl.dart';
import '../../features/study_tools/domain/repositories/study_ai_repository.dart';
import '../../features/study_tools/domain/usecases/generate_flashcards.dart';
import '../../features/study_tools/domain/usecases/generate_quiz.dart';
import '../../features/study_tools/domain/usecases/summarize_note.dart';
import '../../features/study_tools/presentation/cubit/flashcards_cubit.dart';
import '../../features/study_tools/presentation/cubit/quiz_cubit.dart';
import '../../features/study_tools/presentation/cubit/study_hub_cubit.dart';
import '../../features/study_tools/presentation/cubit/summary_cubit.dart';
import '../../features/subjects/domain/entities/note.dart';
import '../../features/subjects/data/repositories/notes_repository_impl.dart';
import '../../features/subjects/data/repositories/subjects_repository_impl.dart';
import '../../features/subjects/domain/repositories/notes_repository.dart';
import '../../features/subjects/domain/repositories/subjects_repository.dart';
import '../../features/subjects/domain/usecases/count_subject_notes.dart';
import '../../features/subjects/domain/usecases/create_note.dart';
import '../../features/subjects/domain/usecases/create_subject.dart';
import '../../features/subjects/domain/usecases/delete_note.dart';
import '../../features/subjects/domain/usecases/delete_subject.dart';
import '../../features/subjects/domain/usecases/get_note.dart';
import '../../features/subjects/domain/usecases/rename_subject.dart';
import '../../features/subjects/domain/usecases/update_note.dart';
import '../../features/subjects/domain/usecases/watch_notes.dart';
import '../../features/subjects/domain/usecases/watch_subjects.dart';
import '../../features/subjects/presentation/cubit/note_editor_cubit.dart';
import '../../features/subjects/presentation/cubit/notes_cubit.dart';
import '../../features/subjects/presentation/cubit/subjects_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // external
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => FirebaseAI.googleAI());

  // repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<SubjectsRepository>(
    () => SubjectsRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<NotesRepository>(
    () => NotesRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<StudyAiRepository>(
    () => StudyAiRepositoryImpl(sl()),
  );

  // use cases
  sl.registerLazySingleton(() => SignIn(sl()));
  sl.registerLazySingleton(() => Register(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));
  sl.registerLazySingleton(() => SendPasswordReset(sl()));
  sl.registerLazySingleton(() => UpdateDisplayName(sl()));
  sl.registerLazySingleton(() => WatchAuthState(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));
  sl.registerLazySingleton(() => WatchSubjects(sl()));
  sl.registerLazySingleton(() => CreateSubject(sl()));
  sl.registerLazySingleton(() => RenameSubject(sl()));
  sl.registerLazySingleton(() => DeleteSubject(sl()));
  sl.registerLazySingleton(() => CountSubjectNotes(sl()));
  sl.registerLazySingleton(() => WatchNotes(sl()));
  sl.registerLazySingleton(() => GetNote(sl()));
  sl.registerLazySingleton(() => CreateNote(sl()));
  sl.registerLazySingleton(() => UpdateNote(sl()));
  sl.registerLazySingleton(() => DeleteNote(sl()));
  sl.registerLazySingleton(() => SummarizeNote(sl(), sl()));
  sl.registerLazySingleton(() => GenerateQuiz(sl()));
  sl.registerLazySingleton(() => GenerateFlashcards(sl()));

  // cubits (new instance per screen)
  sl.registerFactory(() => LoginCubit(sl()));
  sl.registerFactory(() => RegisterCubit(sl()));
  sl.registerFactory(() => ForgotPasswordCubit(sl()));
  sl.registerFactory(() => ProfileCubit(sl(), sl(), sl()));
  sl.registerFactory(() => SubjectsCubit(sl(), sl(), sl(), sl(), sl()));
  sl.registerFactoryParam<NotesCubit, String, void>(
    (subjectId, _) => NotesCubit(subjectId, sl(), sl()),
  );
  sl.registerFactoryParam<NoteEditorCubit, String, String?>(
    (subjectId, noteId) =>
        NoteEditorCubit(subjectId, noteId, sl(), sl(), sl(), sl()),
  );
  sl.registerFactoryParam<StudyHubCubit, String, String>(
    (subjectId, noteId) => StudyHubCubit(subjectId, noteId, sl()),
  );
  sl.registerFactoryParam<SummaryCubit, Note, void>(
    (note, _) => SummaryCubit(note, sl()),
  );
  sl.registerFactoryParam<QuizCubit, Note, void>(
    (note, _) => QuizCubit(note, sl()),
  );
  sl.registerFactoryParam<FlashcardsCubit, Note, void>(
    (note, _) => FlashcardsCubit(note, sl()),
  );
}
