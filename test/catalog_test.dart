import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trade_vocabulary_cards/features/study/data/catalog_loader.dart';
import 'package:trade_vocabulary_cards/features/study/domain/study_repository.dart';
import 'package:trade_vocabulary_cards/features/study/domain/vocabulary.dart';

void main() {
  test('the shipped curriculum has 24 unique terms across three decks', () {
    final catalog = CatalogLoader.parse(
      File('assets/decks.json').readAsStringSync(),
    );
    expect(catalog.decks.length, 3);
    expect(catalog.cards.length, 24);
    expect(catalog.cards.map((card) => card.id).toSet().length, 24);
    expect(catalog.findDeck('it-support')?.topic, DeckTopic.technology);
    expect(catalog.findDeck('invalid'), isNull);
  });

  test(
    'catalog rejects unsupported schemas, duplicate IDs, and blank terms',
    () {
      const card = {
        'id': 'term',
        'term': 'Term',
        'translation': 'Çeviri',
        'example': 'Example',
      };
      String source(List<Map<String, String>> cards) => jsonEncode({
        'version': 1,
        'decks': [
          {'id': 'test', 'topic': 'technology', 'cards': cards},
        ],
      });
      expect(
        () => CatalogLoader.parse('{"version":2,"decks":[]}'),
        throwsA(isA<StudyStoreException>()),
      );
      expect(
        () => CatalogLoader.parse(source([card, card])),
        throwsA(isA<StudyStoreException>()),
      );
      expect(
        () => CatalogLoader.parse(
          source([
            {...card, 'term': ' '},
          ]),
        ),
        throwsA(isA<StudyStoreException>()),
      );
    },
  );
}
