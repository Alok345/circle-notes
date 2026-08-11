import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../assistant/assistant_provider.dart';

// Re-export notes stream and category for UI convenience
export '../assistant/assistant_provider.dart'
    show
        notesStreamProvider,
        selectedCategoryProvider,
        searchQueryProvider,
        searchResultsProvider,
        assistantProvider,
        AssistantState,
        ProcessingStep;
