import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../database/app_database.dart';
import '../../database/note_entity.dart';
import '../../database/note_dao.dart';
import '../../models/summary_result.dart';
import '../../services/ai/gemini_ai_service.dart';
import '../../services/selection/selection_service.dart';

// ─── Database Provider ──────────────────────────────────────────
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final noteDaoProvider = Provider<NoteDao>((ref) {
  return ref.watch(databaseProvider).noteDao;
});

// ─── Notes Stream Provider ───────────────────────────────────────
final notesStreamProvider = StreamProvider<List<Note>>((ref) {
  return ref.watch(noteDaoProvider).watchAllNotes();
});

// ─── Search Provider ────────────────────────────────────────────
final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = FutureProvider.family<List<Note>, String>(
  (ref, query) async {
    if (query.isEmpty) return [];
    return ref.watch(noteDaoProvider).searchNotes(query);
  },
);

// ─── Selected Category Filter ───────────────────────────────────
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

// ─── Secure Storage ─────────────────────────────────────────────
final secureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  ),
);

// ─── API Key Provider ────────────────────────────────────────────
final apiKeyProvider = FutureProvider<String>((ref) async {
  final storage = ref.watch(secureStorageProvider);
  return await storage.read(key: 'gemini_api_key') ?? '';
});

// ─── AI Service Provider ─────────────────────────────────────────
final aiServiceProvider = Provider<GeminiAiService?>((ref) {
  final apiKeyAsync = ref.watch(apiKeyProvider);
  return apiKeyAsync.maybeWhen(
    data: (key) => key.isNotEmpty ? GeminiAiService(apiKey: key) : null,
    orElse: () => null,
  );
});

// ─── Assistant State ─────────────────────────────────────────────
enum ProcessingStep {
  idle,
  waitingForCapture,
  ocrProcessing,
  aiSummarizing,
  saving,
  completed,
  error,
}

class AssistantState {
  final ProcessingStep step;
  final String? errorMessage;
  final Note? lastCreatedNote;

  const AssistantState({
    this.step = ProcessingStep.idle,
    this.errorMessage,
    this.lastCreatedNote,
  });

  AssistantState copyWith({
    ProcessingStep? step,
    String? errorMessage,
    Note? lastCreatedNote,
  }) =>
      AssistantState(
        step: step ?? this.step,
        errorMessage: errorMessage ?? this.errorMessage,
        lastCreatedNote: lastCreatedNote ?? this.lastCreatedNote,
      );

  bool get isProcessing => step != ProcessingStep.idle &&
      step != ProcessingStep.completed &&
      step != ProcessingStep.error;
}

class AssistantNotifier extends StateNotifier<AssistantState> {
  final Ref _ref;

  AssistantNotifier(this._ref) : super(const AssistantState());

  /// Full pipeline: capture → OCR → AI → save
  Future<void> processSelectionResult(String extractedText,
      {String? sourceApp}) async {
    state = state.copyWith(step: ProcessingStep.aiSummarizing);

    try {
      final aiService = _ref.read(aiServiceProvider);
      if (aiService == null) {
        state = state.copyWith(
          step: ProcessingStep.error,
          errorMessage: 'Gemini API key not set. Please configure in Settings.',
        );
        return;
      }

      // AI Summarization
      final result = await aiService.summarize(extractedText);

      state = state.copyWith(step: ProcessingStep.saving);

      // Save to database
      final dao = _ref.read(noteDaoProvider);
      final id = await dao.insertNote(NotesCompanion.insert(
        title: result.title,
        summary: result.summary,
        originalText: extractedText,
        keyPointsJson: result.keyPointsJson,
        importantTermsJson: result.importantTermsJson,
        sourceApp: Value(sourceApp),
        category: Value(result.category),
        language: Value(result.language),
      ));

      final savedNote = await dao.getNoteById(id);
      state = state.copyWith(
        step: ProcessingStep.completed,
        lastCreatedNote: savedNote,
      );
    } catch (e) {
      state = state.copyWith(
        step: ProcessingStep.error,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  void reset() => state = const AssistantState();
}

final assistantProvider =
    StateNotifierProvider<AssistantNotifier, AssistantState>(
  (ref) => AssistantNotifier(ref),
);
