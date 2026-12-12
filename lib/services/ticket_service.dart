// FixMyStreet — Ticket ID Service
// ponytail: generate unique FMS-XXXX ticket IDs

class TicketService {
  const TicketService();

  String generateTicketId() {
    final random = DateTime.now().millisecondsSinceEpoch % 9000 + 1000;
    return 'FMS-$random';
  }
}
