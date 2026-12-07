import 'dart:convert';

import '../domain/study_repository.dart';
import '../domain/vocabulary.dart';

class CatalogLoader {
  static final _validId = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');

  static VocabularyCatalog parse(String source) {
    final Object? root = jsonDecode(source);
    if (root case {'version': 1, 'decks': final List<dynamic> decks}
        when decks.isNotEmpty) {
      final deckIds = <String>{};
      final cardIds = <String>{};
      return VocabularyCatalog(
        List.unmodifiable(
          decks.map((deck) {
            if (deck
                case {
                  'id': final String id,
                  'topic': final String topic,
                  'cards': final List<dynamic> rawCards,
                }
                when _validId.hasMatch(id) &&
                    deckIds.add(id) &&
                    rawCards.isNotEmpty) {
              final type = DeckTopic.values
                  .where((entry) => entry.name == topic)
                  .firstOrNull;
              if (type != null) {
                return VocabularyDeck(
                  id: id,
                  topic: type,
                  cards: List.unmodifiable(
                    rawCards.map((raw) => _card(raw, cardIds)),
                  ),
                );
              }
            }
            throw const StudyStoreException(StudyIssue.invalidData);
          }),
        ),
      );
    }
    throw const StudyStoreException(StudyIssue.invalidData);
  }

  static VocabularyCard _card(Object? raw, Set<String> seen) {
    if (raw
        case {
          'id': final String id,
          'term': final String term,
          'translation': final String translation,
          'example': final String example,
        }
        when _validId.hasMatch(id) &&
            seen.add(id) &&
            [term, translation, example].every(
              (value) => value.trim().isNotEmpty && value.length <= 240,
            )) {
      return VocabularyCard(
        id: id,
        term: term,
        translation: translation,
        example: example,
      );
    }
    throw const StudyStoreException(StudyIssue.invalidData);
  }
}
