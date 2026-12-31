import 'package:flutter_test/flutter_test.dart';
import 'package:sospy_police_response/police_demo_operations.dart';

void main() {
  late PoliceDemoOperationsService service;
  setUp(() => service = PoliceDemoOperationsService());

  test('creates a fictional assignment', () {
    final item = service.createSampleAssignment();
    expect(item.id, 'DEMO-ASG-0001');
    expect(item.status, PoliceDemoAssignmentStatus.assigned);
    expect(item.location, contains('ficticio'));
  });

  test('allows only accepted, en route and on scene sequence', () {
    service.createSampleAssignment();
    expect(service.accept().status, PoliceDemoAssignmentStatus.accepted);
    expect(service.markEnRoute().status, PoliceDemoAssignmentStatus.enRoute);
    expect(service.markOnScene().status, PoliceDemoAssignmentStatus.onScene);
  });

  test('rejects actions without assignment and invalid jumps', () {
    expect(service.accept, throwsStateError);
    service.createSampleAssignment();
    expect(service.markEnRoute, throwsStateError);
    expect(service.markOnScene, throwsStateError);
    expect(service.assignment!.status, PoliceDemoAssignmentStatus.assigned);
  });

  test('reset removes the local assignment', () {
    service.createSampleAssignment();
    service.reset();
    expect(service.assignment, isNull);
    expect(service.accept, throwsStateError);
  });
}
