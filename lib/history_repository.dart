class HistoryEntry {
  final DateTime date;
  final String type; // 'entree', 'sortie', 'commande'
  final String description;

  HistoryEntry({
    required this.date,
    required this.type,
    required this.description,
  });
}

class HistoryRepository {
  HistoryRepository._internal();

  static final HistoryRepository instance = HistoryRepository._internal();

  final List<HistoryEntry> entries = [];

  void addEntry(HistoryEntry entry) {
    entries.insert(0, entry); // les plus récents en premier
  }
}
