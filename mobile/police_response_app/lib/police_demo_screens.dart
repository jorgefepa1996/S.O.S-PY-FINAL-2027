import 'package:flutter/material.dart';
import 'police_demo_auth_service.dart';
import 'police_demo_operations.dart';

class PoliceDemoAuthScreen extends StatefulWidget {
  PoliceDemoAuthScreen({super.key, PoliceDemoAuthService? service})
      : service = service ?? PoliceDemoAuthService();
  final PoliceDemoAuthService service;
  @override State<PoliceDemoAuthScreen> createState() => _PoliceDemoAuthScreenState();
}

class _PoliceDemoAuthScreenState extends State<PoliceDemoAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _badge = TextEditingController(text: 'DEMO-001');
  final _email = TextEditingController(text: 'agente@demo.invalid');
  final _password = TextEditingController();
  final _identifier = TextEditingController(text: 'DEMO-001');
  bool _registering = false, _busy = false;
  String? _error;
  @override void dispose() {
    _name.dispose(); _badge.dispose(); _email.dispose(); _password.dispose(); _identifier.dispose(); super.dispose();
  }
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _busy = true; _error = null; });
    try {
      final account = _registering
          ? await widget.service.register(name: _name.text, badgeCode: _badge.text, email: _email.text, password: _password.text)
          : await widget.service.signIn(identifier: _identifier.text, password: _password.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
        builder: (_) => PoliceDemoHomeScreen(service: widget.service, account: account)));
    } catch (error) {
      if (mounted) setState(() => _error = error.toString().replaceFirst('Bad state: ', '').replaceFirst('Invalid argument(s): ', ''));
    } finally { if (mounted) setState(() => _busy = false); }
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('S.O.S-PY · Acceso policial demo')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460),
      child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(24), children: [
        const Icon(Icons.local_police, size: 64),
        const Chip(avatar: Icon(Icons.science_outlined), label: Text('MODO DEMOSTRACIÓN · SIN CONEXIÓN')),
        Text(_registering ? 'Crear agente ficticio' : 'Ingresar como agente demo',
          textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        const Text('Esta cuenta existe solo en este dispositivo. No es una identidad policial real y no puede recibir ni enviar despachos institucionales.', textAlign: TextAlign.center),
        const SizedBox(height: 20),
        Form(key: _formKey, child: Column(children: [
          if (_registering) ...[
            TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Nombre ficticio'),
              validator: (v) => (v?.trim().length ?? 0) < 3 ? 'Ingrese al menos 3 caracteres.' : null),
            TextFormField(controller: _badge, decoration: const InputDecoration(labelText: 'Código ficticio (DEMO-001)'),
              validator: (v) => !(v?.trim().toUpperCase().startsWith('DEMO-') ?? false) ? 'El código debe comenzar con DEMO-.' : null),
            TextFormField(controller: _email, decoration: const InputDecoration(labelText: 'Correo ficticio (@demo.invalid)'),
              validator: (v) => !(v?.trim().toLowerCase().endsWith('@demo.invalid') ?? false) ? 'Use un correo @demo.invalid.' : null),
          ] else TextFormField(controller: _identifier, decoration: const InputDecoration(labelText: 'Código DEMO o correo ficticio'),
            validator: (v) => v == null || v.trim().isEmpty ? 'Ingrese su código o correo.' : null),
          TextFormField(controller: _password, obscureText: true,
            decoration: const InputDecoration(labelText: 'Contraseña demo'),
            validator: (v) => (v?.length ?? 0) < 6 ? 'Use al menos 6 caracteres.' : null),
        ])),
        if (_error != null) ...[const SizedBox(height: 12), Text(_error!, style: const TextStyle(color: Colors.redAccent))],
        const SizedBox(height: 18),
        FilledButton(onPressed: _busy ? null : _submit,
          child: Text(_busy ? 'Procesando…' : _registering ? 'Crear cuenta ficticia' : 'Ingresar al modo demo')),
        TextButton(onPressed: _busy ? null : () => setState(() { _registering = !_registering; _error = null; }),
          child: Text(_registering ? 'Ya tengo cuenta demo · Ingresar' : 'Crear una cuenta policial ficticia')),
      ]))),
  );
}

class PoliceDemoHomeScreen extends StatefulWidget {
  const PoliceDemoHomeScreen({super.key, required this.service, required this.account, this.operations});
  final PoliceDemoAuthService service;
  final PoliceDemoAccount account;
  final PoliceDemoOperationsService? operations;
  @override State<PoliceDemoHomeScreen> createState() => _PoliceDemoHomeScreenState();
}

class _PoliceDemoHomeScreenState extends State<PoliceDemoHomeScreen> {
  late final PoliceDemoOperationsService _operations;
  @override void initState() {
    super.initState();
    _operations = widget.operations ?? PoliceDemoOperationsService();
    _operations.createSampleAssignment();
  }

  Future<void> _logout() async {
    await widget.service.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute<void>(
      builder: (_) => PoliceDemoAuthScreen(service: widget.service)), (_) => false);
  }

  void _advance(PoliceDemoAssignment Function() action) {
    try { setState(action); }
    on StateError catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message.toString())));
    }
  }

  String get _statusLabel {
    switch (_operations.assignment?.status) {
      case PoliceDemoAssignmentStatus.assigned: return 'Asignada · pendiente de aceptación';
      case PoliceDemoAssignmentStatus.accepted: return 'Aceptada';
      case PoliceDemoAssignmentStatus.enRoute: return 'En camino';
      case PoliceDemoAssignmentStatus.onScene: return 'En escena';
      case null: return 'Sin asignación demo';
    }
  }

  @override Widget build(BuildContext context) {
    final assignment = _operations.assignment;
    final status = assignment?.status;
    return Scaffold(
      appBar: AppBar(title: const Text('S.O.S-PY · Panel policial demo'),
        actions: [IconButton(tooltip: 'Cerrar sesión demo', onPressed: _logout, icon: const Icon(Icons.logout))]),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        const Chip(avatar: Icon(Icons.shield_outlined), label: Text('MODO DEMOSTRACIÓN · OFFLINE')),
        const Icon(Icons.local_police, size: 64),
        Text('Bienvenido, ' + widget.account.name, style: Theme.of(context).textTheme.headlineSmall),
        ListTile(title: const Text('Identificador ficticio'), subtitle: Text(widget.account.badgeCode)),
        ListTile(title: const Text('Correo local ficticio'), subtitle: Text(widget.account.email)),
        const Divider(),
        Text('Asignación de prueba', style: Theme.of(context).textTheme.titleLarge),
        if (assignment != null) ...[
          ListTile(leading: const Icon(Icons.assignment_outlined), title: Text(assignment.title),
            subtitle: Text(assignment.id + ' · ' + assignment.location)),
          ListTile(leading: const Icon(Icons.flag_outlined), title: const Text('Estado de la unidad'),
            subtitle: Text(_statusLabel)),
          if (status == PoliceDemoAssignmentStatus.assigned)
            FilledButton.icon(onPressed: () => _advance(_operations.accept),
              icon: const Icon(Icons.check), label: const Text('Aceptar asignación')),
          if (status == PoliceDemoAssignmentStatus.accepted)
            FilledButton.icon(onPressed: () => _advance(_operations.markEnRoute),
              icon: const Icon(Icons.directions_car), label: const Text('Marcar EN CAMINO')),
          if (status == PoliceDemoAssignmentStatus.enRoute)
            FilledButton.icon(onPressed: () => _advance(_operations.markOnScene),
              icon: const Icon(Icons.place), label: const Text('Marcar EN ESCENA')),
          if (status == PoliceDemoAssignmentStatus.onScene)
            const ListTile(leading: Icon(Icons.verified_outlined), title: Text('Secuencia demo completada')),
        ],
        const SizedBox(height: 12),
        const Text('Esta asignación y sus cambios de estado son ficticios y locales a esta sesión. No se envían al Dashboard ni al backend; no se activa GPS, FCM, Socket.IO ni ningún servidor.', textAlign: TextAlign.center),
        const SizedBox(height: 16),
        OutlinedButton.icon(onPressed: _logout, icon: const Icon(Icons.logout), label: const Text('Cerrar sesión')),
      ]),
    );
  }
}
