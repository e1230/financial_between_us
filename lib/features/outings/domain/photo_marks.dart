import 'group_outing.dart';

/// Whole pesos marked for each person across [photos] (the sum of their
/// boxes), in the order they first appear.
Map<String, int> consumedByPerson(Iterable<OutingPhoto> photos) {
  final out = <String, int>{};
  for (final photo in photos) {
    for (final mark in photo.marks) {
      out[mark.uid] = (out[mark.uid] ?? 0) + mark.amount;
    }
  }
  return out;
}

/// How many boxes each person has across [photos].
Map<String, int> marksCountByPerson(Iterable<OutingPhoto> photos) {
  final out = <String, int>{};
  for (final photo in photos) {
    for (final mark in photo.marks) {
      out[mark.uid] = (out[mark.uid] ?? 0) + 1;
    }
  }
  return out;
}

/// Whole pesos of every box of [photos].
int markedTotal(Iterable<OutingPhoto> photos) =>
    consumedByPerson(photos).values.fold(0, (sum, v) => sum + v);
