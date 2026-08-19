import 'package:flutter_test/flutter_test.dart';
import 'package:opscare/features/tickets/domain/ticket.dart';

void main() {
  group('PriorityAssistant', () {
    test('marks electrical water hazard critical', () {
      expect(
        PriorityAssistant.suggest('water leaking near electricity'),
        TicketPriority.critical,
      );
    });
    test('marks comfort issue medium', () {
      expect(
        PriorityAssistant.suggest('aircond not cold'),
        TicketPriority.medium,
      );
    });
    test('uses low as safe default', () {
      expect(PriorityAssistant.suggest('paint is scuffed'), TicketPriority.low);
    });
  });
}
