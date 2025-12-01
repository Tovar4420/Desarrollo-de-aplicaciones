# PrintLoan - Sistema de Préstamo de Impresoras y Maquinaria Industrial

## Descripción
Sistema de gestión de préstamos de impresoras industriales y maquinaria de tipografía para talleres. Incluye control de consumibles (tinta/placas), historiales de uso, registro de horas y órdenes de mantenimiento preventivo.

## Desarrollado por
**Michael Aldo Tovar Arias**

## Tecnologías
- Flutter 3.x
- Firebase (Firestore, Authentication)
- Provider (State Management)

## Requisitos Funcionales Implementados (MVP)

### RF1: Reserva y checkout/checkin con consumibles
- Los clientes pueden reservar máquinas especificando proyecto, horas estimadas y fechas
- Sistema de check-in/check-out con registro de consumibles utilizados
- Cálculo automático de costos

### RF2: Registro de horas de uso y programación de mantenimiento
- Registro automático de horas de uso por máquina
- Programación de mantenimiento preventivo según horas acumuladas
- Alertas cuando una máquina necesita mantenimiento

### RF3: Tickets de fallo y órdenes de reparación
- Clientes pueden crear tickets reportando problemas
- Sistema de prioridades (baja, media, alta, crítica)
- Seguimiento del estado del ticket

### RF4: Inventario de consumibles y alertas
- Gestión completa del inventario de consumibles
- Alertas de stock bajo
- Registro de entregas y reposiciones

### RF5: Roles técnicos/usuarios/admin
- **Cliente**: Reservar máquinas, ver historial, crear tickets
- **Técnico**: Gestionar stock, realizar mantenimientos
- **Gestor**: Programar mantenimientos, ver reportes
- **Admin**: Control total, bloquear máquinas

### RF6: Historial de uso y consumo
- Historial completo de reservas por usuario
- Historial de mantenimientos por máquina
- Reportes de consumo y costos

## Historias de Usuario Implementadas

### Cliente (HU-C)
- **HU-C1**: Reservar máquina por proyecto y ver consumibles necesarios ✅
- **HU-C2**: Indicar horas estimadas de uso ✅
- **HU-C3**: Reportar problemas y solicitar mantenimiento ✅
- **HU-C4**: Ver historial de uso y mantenimiento de la máquina ✅

### Empleado/Administrador (HU-E)
- **HU-E1**: Técnico registrar consumibles entregados y reponer stock ✅
- **HU-E2**: Gestor programar mantenimiento preventivo según horas de uso ✅
- **HU-E3**: Admin bloquear máquina por falla crítica ✅
- **HU-E4**: Gestor ver reportes de consumo y costos ✅

## Estructura del Proyecto

```
lib/
├── main.dart                 # Punto de entrada
├── models/                   # Modelos de datos
│   ├── user_model.dart
│   ├── machine_model.dart
│   ├── reservation_model.dart
│   ├── consumable_model.dart
│   ├── ticket_model.dart
│   └── maintenance_model.dart
├── providers/                # State management
│   ├── auth_provider.dart
│   ├── machines_provider.dart
│   ├── reservations_provider.dart
│   ├── consumables_provider.dart
│   ├── tickets_provider.dart
│   └── maintenance_provider.dart
├── screens/                  # Pantallas
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── client/
│   │   ├── client_home_screen.dart
│   │   ├── machines_screen.dart
│   │   ├── create_reservation_screen.dart
│   │   ├── my_reservations_screen.dart
│   │   └── my_tickets_screen.dart
│   ├── employee/
│   │   ├── employee_home_screen.dart
│   │   ├── manage_reservations_screen.dart
│   │   ├── consumables_screen.dart
│   │   └── maintenance_screen.dart
│   ├── admin/
│   │   ├── admin_home_screen.dart
│   │   ├── manage_machines_screen.dart
│   │   └── reports_screen.dart
│   └── shared/
│       ├── main_navigator.dart
│       └── profile_screen.dart
├── widgets/                  # Widgets reutilizables
│   ├── machine_card.dart
│   └── reservation_card.dart
└── utils/                    # Utilidades
    ├── app_theme.dart
    ├── constants.dart
    └── date_helpers.dart
```

## Configuración de Firebase

1. Crear proyecto en Firebase Console
2. Habilitar Authentication (Email/Password)
3. Crear base de datos Firestore
4. Descargar `google-services.json` (Android) o `GoogleService-Info.plist` (iOS)
5. Ejecutar `flutterfire configure`

### Reglas de Firestore
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null;
    }
    match /machines/{machineId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
    match /reservations/{reservationId} {
      allow read, write: if request.auth != null;
    }
    match /consumables/{consumableId} {
      allow read, write: if request.auth != null;
    }
    match /tickets/{ticketId} {
      allow read, write: if request.auth != null;
    }
    match /maintenance/{maintenanceId} {
      allow read, write: if request.auth != null;
    }
    match /usage_history/{historyId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## Instalación

```bash
# Clonar repositorio
git clone https://github.com/tu-usuario/printloan.git

# Instalar dependencias
flutter pub get

# Ejecutar en modo debug
flutter run
```

## Capturas de Pantalla

### Pantallas Cliente
- Inicio con máquinas disponibles
- Lista de máquinas con filtros
- Crear reservación
- Mis reservas (activas/completadas)
- Crear ticket de soporte

### Pantallas Empleado
- Dashboard con estadísticas
- Gestión de reservas (check-in/check-out)
- Inventario de consumibles
- Programación de mantenimiento

### Pantallas Admin
- Panel de administración
- Gestión de máquinas (bloquear/desbloquear)
- Reportes de uso y consumo

## Licencia
Proyecto académico - Universidad Continental
Desarrollo de Aplicaciones Móviles - Semana 16

## Contacto
Michael Aldo Tovar Arias
