const List<String> _quotes = <String>[
  'Small thank-yous grow deep roots.',
  'Tender things still become strong.',
  'A quiet day can still bloom beautifully.',
  'Growth often looks like returning softly to yourself.',
  'What you water with care becomes part of your light.',
  'Even one grateful thought can open the morning.',
  'Gentleness is a kind of strength.',
  'A little attention changes the whole garden.',
];

String quoteForDay(DateTime date) {
  final dayOfYear = date.difference(DateTime(date.year)).inDays;
  return _quotes[dayOfYear % _quotes.length];
}
