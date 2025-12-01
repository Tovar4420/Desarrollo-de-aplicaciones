class AppConstants {
  // Colecciones de Firestore
  static const String usersCollection = 'users';
  static const String machinesCollection = 'machines';
  static const String reservationsCollection = 'reservations';
  static const String consumablesCollection = 'consumables';
  static const String ticketsCollection = 'tickets';
  static const String maintenanceCollection = 'maintenance';
  static const String usageHistoryCollection = 'usage_history';

  // Mensajes
  static const String errorGeneral = 'Ha ocurrido un error. Intenta de nuevo.';
  static const String errorConnection = 'Error de conexión. Verifica tu internet.';
  static const String successReservation = 'Reserva creada exitosamente';
  static const String successCheckIn = 'Check-in realizado exitosamente';
  static const String successCheckOut = 'Check-out realizado exitosamente';
  static const String successTicket = 'Ticket creado exitosamente';

  // Configuración de mantenimiento
  static const double defaultMaintenanceInterval = 100.0; // horas
  static const double maintenanceWarningThreshold = 10.0; // horas restantes
}
