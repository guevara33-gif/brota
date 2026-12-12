import 'package:flutter_test/flutter_test.dart';

import 'package:brota/core/utils/date_utils.dart';
import 'package:brota/core/utils/form_validators.dart';

void main() {
  group('FormValidators', () {
    test('acepta nombres con acentos y espacios', () {
      expect(FormValidators.validateName('Ana Gabriela Guevara Martínez'), isNull);
    });

    test('rechaza nombres con símbolos', () {
      expect(FormValidators.validateName('<script>'), isNotNull);
    });

    test('la contraseña nueva exige letras y números', () {
      expect(FormValidators.validateNewPassword('soloLetras'), isNotNull);
      expect(FormValidators.validateNewPassword('brota2026'), isNull);
    });

    test('valida nombre de hábito', () {
      expect(FormValidators.validateHabitName('Leer 10 páginas'), isNull);
      expect(FormValidators.validateHabitName('a'), isNotNull);
      expect(FormValidators.validateHabitName('drop{}'), isNotNull);
    });
  });

  group('DateKeys', () {
    test('formatea yyyy-MM-dd', () {
      expect(DateKeys.of(DateTime(2026, 3, 7)), '2026-03-07');
    });

    test('lastDays termina hoy', () {
      final List<DateTime> days = DateKeys.lastDays(7);
      expect(days.length, 7);
      expect(DateKeys.of(days.last), DateKeys.today());
    });
  });
}
