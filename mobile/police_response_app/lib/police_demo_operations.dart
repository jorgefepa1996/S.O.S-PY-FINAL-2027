enum PoliceDemoAssignmentStatus { assigned, accepted, enRoute, onScene }

class PoliceDemoAssignment {
  const PoliceDemoAssignment({
    required this.id,
    required this.title,
    required this.location,
    required this.status,
  });

  final String id;
  final String title;
  final String location;
  final PoliceDemoAssignmentStatus status;

  PoliceDemoAssignment copyWith({PoliceDemoAssignmentStatus? status}) =>
      PoliceDemoAssignment(
        id: id,
        title: title,
        location: location,
        status: status ?? this.status,
      );
}

/// Máquina de estados local para demostración. No usa red, GPS ni servicios institucionales.
class PoliceDemoOperationsService {
  PoliceDemoAssignment? _assignment;

  PoliceDemoAssignment? get assignment => _assignment;

  PoliceDemoAssignment createSampleAssignment() {
    _assignment = const PoliceDemoAssignment(
      id: 'DEMO-ASG-0001',
      title: 'Asistencia ciudadana de prueba',
      location: 'Punto ficticio · Asunción',
      status: PoliceDemoAssignmentStatus.assigned,
    );
    return _assignment!;
  }

  PoliceDemoAssignment accept() => _transition(
        PoliceDemoAssignmentStatus.assigned,
        PoliceDemoAssignmentStatus.accepted,
      );

  PoliceDemoAssignment markEnRoute() => _transition(
        PoliceDemoAssignmentStatus.accepted,
        PoliceDemoAssignmentStatus.enRoute,
      );

  PoliceDemoAssignment markOnScene() => _transition(
        PoliceDemoAssignmentStatus.enRoute,
        PoliceDemoAssignmentStatus.onScene,
      );

  PoliceDemoAssignment _transition(
    PoliceDemoAssignmentStatus expected,
    PoliceDemoAssignmentStatus next,
  ) {
    final current = _assignment;
    if (current == null) {
      throw StateError('No hay una asignación demo cargada.');
    }
    if (current.status != expected) {
      throw StateError('Transición demo no permitida desde ${current.status.name}.');
    }
    _assignment = current.copyWith(status: next);
    return _assignment!;
  }

  void reset() {
    _assignment = null;
  }
}
