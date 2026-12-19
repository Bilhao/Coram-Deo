import 'package:coramdeo/app/plano_de_vida/data.dart';
import 'package:coramdeo/app/plano_de_vida/provider.dart';
import 'package:coramdeo/utils/notification.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PlanoDeVidaProvider helpers', () {
    test('parseDateSet evita falso positivo de substring ("1/1/2026" vs "11/1/2026")', () {
      final dates = PlanoDeVidaProvider.parseDateSet(
        '11/1/2026, 21/1/2026, 31/1/2026',
      );
      expect(dates.contains('1/1/2026'), isFalse);
      expect(dates.contains('11/1/2026'), isTrue);
      expect(dates.contains('21/1/2026'), isTrue);
      expect(dates.contains('31/1/2026'), isTrue);
      expect(dates.length, 3);
    });

    test('parseDateSet trata nulos e espaços vazios', () {
      expect(PlanoDeVidaProvider.parseDateSet(null), isEmpty);
      expect(PlanoDeVidaProvider.parseDateSet('   '), isEmpty);
      expect(PlanoDeVidaProvider.parseDateSet(' , 5/12/2026 , '), {'5/12/2026'});
    });

    test('parseWeekdayList normaliza, remove duplicatas e faz fallback para todos os dias', () {
      expect(
        PlanoDeVidaProvider.parseWeekdayList(null),
        [1, 2, 3, 4, 5, 6, 7],
      );
      expect(
        PlanoDeVidaProvider.parseWeekdayList(''),
        [1, 2, 3, 4, 5, 6, 7],
      );
      expect(
        PlanoDeVidaProvider.parseWeekdayList('5, 1, 3, 3, 9, invalid'),
        [1, 3, 5],
      );
    });

    test('formatCanonicalTime formata sempre em 24h HH:mm', () {
      expect(
        PlanoDeVidaProvider.formatCanonicalTime(const TimeOfDay(hour: 7, minute: 5)),
        '07:05',
      );
      expect(
        PlanoDeVidaProvider.formatCanonicalTime(const TimeOfDay(hour: 0, minute: 0)),
        '00:00',
      );
      expect(
        PlanoDeVidaProvider.formatCanonicalTime(const TimeOfDay(hour: 19, minute: 30)),
        '19:30',
      );
    });
  });

  group('Notification IDs e agendamento', () {
    test('generateNotificationId gera IDs positivos, únicos entre AM/PM e dias da semana', () {
      final db = PlanoDeVida();
      final idMorning = db.generateNotificationId(1, '7:00 AM');
      final idEvening = db.generateNotificationId(1, '7:00 PM');
      final idCanonical = db.generateNotificationId(1, '07:00');
      final idMonday = db.generateNotificationId(1, '07:00', weekday: 1);
      final idTuesday = db.generateNotificationId(1, '07:00', weekday: 2);
      final idOtherItem = db.generateNotificationId(2, '07:00');

      expect(idMorning, equals(idCanonical));
      expect(idMorning, isNot(equals(idEvening)));
      expect(idMonday, isNot(equals(idTuesday)));
      expect(idMorning, isNot(equals(idMonday)));
      expect(idMorning, isNot(equals(idOtherItem)));

      for (final id in [idMorning, idEvening, idMonday, idTuesday, idOtherItem]) {
        expect(id, greaterThan(0));
        expect(id, lessThanOrEqualTo(0x7FFFFFFF));
      }
    });

    test('nextScheduledDateTime avança para o próximo dia quando horário já passou', () {
      // Sábado, 19/12/2026 às 14:00
      final now = DateTime(2026, 12, 19, 14, 0);

      final pastTime = Notifier.nextScheduledDateTime(
        const TimeOfDay(hour: 7, minute: 30),
        now: now,
      );
      expect(pastTime, DateTime(2026, 12, 20, 7, 30));

      final futureTime = Notifier.nextScheduledDateTime(
        const TimeOfDay(hour: 18, minute: 0),
        now: now,
      );
      expect(futureTime, DateTime(2026, 12, 19, 18, 0));

      // Próxima segunda-feira (weekday = 1)
      final nextMonday = Notifier.nextScheduledDateTime(
        const TimeOfDay(hour: 8, minute: 0),
        weekday: 1,
        now: now,
      );
      expect(nextMonday, DateTime(2026, 12, 21, 8, 0));
      expect(nextMonday.weekday, DateTime.monday);
    });
  });
}
