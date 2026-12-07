enum DeckTopic { technology, hospitality, workshop }

class VocabularyCard {
  const VocabularyCard({
    required this.id,
    required this.term,
    required this.translation,
    required this.example,
  });

  final String id;
  final String term;
  final String translation;
  final String example;
}

class VocabularyDeck {
  const VocabularyDeck({
    required this.id,
    required this.topic,
    required this.cards,
  });

  final String id;
  final DeckTopic topic;
  final List<VocabularyCard> cards;
}

class VocabularyCatalog {
  const VocabularyCatalog(this.decks);
  final List<VocabularyDeck> decks;

  VocabularyDeck? findDeck(String id) {
    for (final deck in decks) {
      if (deck.id == id) return deck;
    }
    return null;
  }

  Iterable<VocabularyCard> get cards => decks.expand((deck) => deck.cards);
}
