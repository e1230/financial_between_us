import 'package:financial_between_us/features/groups/domain/invite_link.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InviteLink.codeOf', () {
    test('reads and normalizes the code of an invitation', () {
      expect(
        InviteLink.codeOf(Uri.parse('https://fbu.example.dev/g/LIQ-7K4P')),
        'LIQ-7K4P',
      );
      expect(
        InviteLink.codeOf(Uri.parse('https://fbu.example.dev/g/liq7k4p/')),
        'LIQ-7K4P',
      );
    });

    test('ignores other links and malformed codes', () {
      for (final link in [
        'http://fbu.example.dev/g/LIQ-7K4P', // not https
        'https://fbu.example.dev/LIQ-7K4P',
        'https://fbu.example.dev/g/',
        'https://fbu.example.dev/g/LIQ-7K4P/extra',
        'https://fbu.example.dev/x/LIQ-7K4P',
        'https://fbu.example.dev/g/LIQ-0000', // 0 is not a code character
        'https://fbu.example.dev/g/LI-7K4P',
      ]) {
        expect(InviteLink.codeOf(Uri.parse(link)), isNull, reason: link);
      }
    });
  });

  test('InviteLink.build replaces the path of the base', () {
    final link = InviteLink.build(
      Uri.parse('https://fbu.example.dev/v1?x=1'),
      'LIQ-7K4P',
    );
    expect('$link', 'https://fbu.example.dev/g/LIQ-7K4P');
    expect(InviteLink.codeOf(link), 'LIQ-7K4P');
  });
}
