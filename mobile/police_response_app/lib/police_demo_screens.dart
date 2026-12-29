import 'package:flutter/material.dart';
import 'police_demo_auth_service.dart';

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
              keyboardType: TextInputType.emailAddress,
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

class PoliceDemoHomeScreen extends StatelessWidget {
  const PoliceDemoHomeScreen({super.key, required this.service, required this.account});
  final PoliceDemoAuthService service;
  final PoliceDemoAccount account;
  Future<void> _logout(BuildContext context) async {
    await service.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute<void>(
      builder: (_) => PoliceDemoAuthScreen(service: service)), (_) => false);
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('S.O.S-PY · Panel policial demo'),
      actions: [IconButton(tooltip: 'Cerrar sesión demo', onPressed: () => _logout(context), icon: const Icon(Icons.logout))]),
    body: ListView(padding: const EdgeInsets.all(24), children: [
      const Chip(avatar: Icon(Icons.shield_outlined), label: Text('MODO DEMOSTRACIÓN · OFFLINE')),
      const Icon(Icons.local_police, size: 64),
      Text('Bienvenido, ${account.name}', style: Theme.of(context).textTheme.headlineSmall),
      ListTile(title: const Text('Identificador ficticio'), subtitle: Text(account.badgeCode)),
      ListTile(title: const Text('Correo local ficticio'), subtitle: Text(account.email)),
      const Divider(),
      const Text('Sesión local iniciada. En esta etapa no se consultan asignaciones ni se activa GPS, FCM, Socket.IO o ningún servidor. La simulación de emergencias y estados se conectará en la siguiente tarea.', textAlign: TextAlign.center),
      const SizedBox(height: 16),
      OutlinedButton.icon(onPressed: () => _logout(context), icon: const Icon(Icons.logout), label: const Text('Cerrar sesión')),
    ]),
  );
}
