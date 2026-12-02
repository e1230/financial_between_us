// DECISIÓN: the default date of a section is today when it falls inside the
// event and the first day otherwise (the handoff says "la de inicio, u hoy
// si cae dentro del rango"); the event dates never limit what can be picked.
/// The date a new section starts with: today when it falls inside the days of
/// the event, the first day otherwise.
DateTime sectionDefaultDate({
  required DateTime dateFrom,
  DateTime? dateTo,
  required DateTime now,
}) {
  DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
  final today = day(now);
  final first = day(dateFrom);
  final last = day(dateTo ?? dateFrom);
  final inside = !today.isBefore(first) && !today.isAfter(last);
  return inside ? now : dateFrom;
}
