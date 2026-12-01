import '../database/app_database.dart';

/// Aggregated totals for a single event.
class EventTotals {
  const EventTotals({
    required this.totalReceivedCash,
    required this.totalGivenCash,
    required this.receivedCount,
    required this.givenCount,
    required this.receivedItemCount,
    required this.givenItemCount,
  });

  static const empty = EventTotals(
    totalReceivedCash: 0,
    totalGivenCash: 0,
    receivedCount: 0,
    givenCount: 0,
    receivedItemCount: 0,
    givenItemCount: 0,
  );

  final double totalReceivedCash;
  final double totalGivenCash;
  final int receivedCount;
  final int givenCount;
  final int receivedItemCount;
  final int givenItemCount;

  int get totalEntries => receivedCount + givenCount;

  /// Positive means we received more than we gave.
  double get netBalance => totalReceivedCash - totalGivenCash;
}

/// Event paired with its live totals.
class EventWithTotals {
  const EventWithTotals({
    required this.event,
    required this.totals,
  });

  final EventRow event;
  final EventTotals totals;
}

/// Aggregated exchange summary for one person (either per-event or global).
class PersonSummary {
  const PersonSummary({
    required this.personName,
    required this.normalizedName,
    this.village,
    this.relation,
    required this.totalReceived,
    required this.totalGiven,
    required this.receivedCount,
    required this.givenCount,
  });

  final String personName;
  final String normalizedName;
  final String? village;
  final String? relation;
  final double totalReceived;
  final double totalGiven;
  final int receivedCount;
  final int givenCount;

  /// Positive = they gave us more than we gave them (we owe / should return).
  /// Negative = we gave them more than they gave us.
  double get netBalance => totalReceived - totalGiven;

  int get totalCount => receivedCount + givenCount;
}

/// Autocomplete suggestion for a person.
class PersonSuggestion {
  const PersonSuggestion({
    required this.personName,
    required this.normalizedName,
    this.village,
    this.relation,
  });

  final String personName;
  final String normalizedName;
  final String? village;
  final String? relation;
}

/// Full cross-event history for a person.
class PersonHistory {
  const PersonHistory({
    required this.summary,
    required this.items,
  });

  final PersonSummary summary;
  final List<PersonHistoryItem> items;
}

class PersonHistoryItem {
  const PersonHistoryItem({
    required this.entry,
    required this.eventTitle,
    required this.eventType,
  });

  final EntryRow entry;
  final String eventTitle;
  final String eventType;
}
