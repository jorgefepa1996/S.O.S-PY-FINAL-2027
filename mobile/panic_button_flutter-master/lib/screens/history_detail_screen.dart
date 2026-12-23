import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'dart:ui';
import '../theme.dart';
import '../widgets/command_center_background.dart';
import '../widgets/pulse_marker.dart';

class HistoryDetailScreen extends StatelessWidget {
  final Map<String, dynamic> emergencyData;

  const HistoryDetailScreen({
    super.key,
    required this.emergencyData,
  });

  @override
  Widget build(BuildContext context) {
    final timestamp = emergencyData['activatedAt'] as Timestamp?;
    final deactivatedAt = emergencyData['deactivatedAt'] as Timestamp?;
    final status = emergencyData['status'] ?? 'unknown';
    final bool isResolved = status == 'cancelled' || status == 'resolved' || 
        status == 'cancelled_by_user' || status == 'resolved_by_user';
    
    final dateTime = timestamp?.toDate() ?? DateTime.now();
    final dateStr = DateFormat('dd MMMM yyyy').format(dateTime);
    final timeStr = DateFormat('hh:mm a').format(dateTime);
    
    final locationDetails = emergencyData['locationDetails'] as Map<String, dynamic>?;
    final street = locationDetails?['street'] ?? 'Ubicación desconocida';
    final city = locationDetails?['city'] ?? '';
    final neighborhood = locationDetails?['neighborhood'] ?? '';
    final reference = locationDetails?['referencePoint'] ?? '';

    final GeoPoint? initialLoc = emergencyData['initialLocation'] as GeoPoint?;
    final LatLng position = initialLoc != null 
        ? LatLng(initialLoc.latitude, initialLoc.longitude)
        : const LatLng(0, 0);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('DETALLE DE ALERTA'),
        centerTitle: true,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.transparent),
          ),
        ),
      ),
      body: CommandCenterBackground(
        child: SafeArea(
          child: Column(
            children: [
              // 1. Mapa de la Ubicación
              Expanded(
                flex: 4,
                child: Container(
                  margin: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: position,
                        initialZoom: 16,
                        interactionOptions: const InteractionOptions(
                          flags: InteractiveFlag.all,
                        ),
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
                          subdomains: const ['a', 'b', 'c', 'd'],
                          retinaMode: RetinaMode.isHighDensity(context),
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: position,
                              width: 60,
                              height: 60,
                              child: PulseMarker(
                                color: isResolved ? Colors.greenAccent : AppTheme.red600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 2. Panel de Detalles
              Expanded(
                flex: 5,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStatusHeader(status, isResolved),
                        const SizedBox(height: 24),
                        _buildInfoSection(
                          icon: Icons.calendar_today_rounded,
                          title: 'ACTIVACIÓN',
                          content: dateStr,
                          subtitle: 'Hora: $timeStr',
                          extra: deactivatedAt != null
                              ? 'Finalizada: ${DateFormat('dd MMM yyyy, hh:mm a').format(deactivatedAt.toDate())}'
                              : null,
                        ),
                        const SizedBox(height: 24),
                        
                        _buildInfoSection(
                          icon: Icons.location_on_rounded,
                          title: 'UBICACIÓN DEL INCIDENTE',
                          content: street,
                          subtitle: '$neighborhood, $city',
                          extra: reference.isNotEmpty ? 'Ref: $reference' : null,
                        ),
                        const Divider(color: Colors.white10, height: 32),
                        
                        // 2.2 Cronología Detallada (Timeline)
                        const Row(
                          children: [
                            Icon(Icons.access_time_filled_rounded, color: AppTheme.blue400, size: 16),
                            SizedBox(width: 8),
                            Text(
                              'CRONOLOGÍA DETALLADA',
                              style: TextStyle(
                                color: Colors.white30,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _buildTimeline(emergencyData),
                        
                        const Divider(color: Colors.white10, height: 32),
                        
                        _buildInfoSection(
                          icon: Icons.info_outline_rounded,
                          title: 'ID DE SEGUIMIENTO',
                          content: emergencyData['emergencyId'] ?? 'N/A',
                          subtitle: 'Trigger: ${emergencyData['triggerType'] ?? 'Manual'}',
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeline(Map<String, dynamic> data) {
    final emergencyId = data['emergencyId'];
    if (emergencyId == null) return const SizedBox.shrink();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('emergency_history')
          .doc(emergencyId)
          .collection('logs')
          .orderBy('timestamp', descending: false)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('Error cargando cronología', style: TextStyle(color: Colors.white24));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(20),
            child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.blue400),
          ));
        }

        // 1. Obtener logs de la subcolección
        final logs = snapshot.data?.docs.map((doc) => doc.data() as Map<String, dynamic>).toList() ?? [];
        
        // 2. Reconstruir lista combinada
        final List<Map<String, dynamic>> combinedEvents = [];
        
        // Evento Base: Activación
        if (data['activatedAt'] != null) {
          combinedEvents.add({
            'timestamp': data['activatedAt'],
            'message': 'Alerta activada',
            'status': 'activated',
            'source': 'mobile',
          });
        }
        
        // Evento: Operador Conectado (attendingAt)
        if (data['attendingAt'] != null) {
          combinedEvents.add({
            'timestamp': data['attendingAt'],
            'message': 'Centro de Comando conectado - Gestión iniciada',
            'status': 'attending',
            'source': 'dashboard',
            'operator': data['assignedOperator'],
          });
        }
        
        // Eventos: Comentarios / Notas de Operador
        if (data['comments'] != null && data['comments'] is List) {
          for (var comment in (data['comments'] as List)) {
            combinedEvents.add({
              'timestamp': comment['timestamp'],
              'message': comment['text'],
              'status': 'comment',
              'source': 'dashboard',
              'operator': comment['operator'],
            });
          }
        }
        
        // Evento: Resolución / Cancelación
        final Timestamp? resolvedAt = data['resolvedAt'] as Timestamp?;
        final Timestamp? cancelledAt = data['cancelledAt'] as Timestamp?;
        final Timestamp? deactivatedAt = data['deactivatedAt'] as Timestamp?;
        
        if (resolvedAt != null || cancelledAt != null || deactivatedAt != null) {
          final ts = resolvedAt ?? cancelledAt ?? deactivatedAt;
          final msg = resolvedAt != null ? 'Emergencia Resuelta' : (cancelledAt != null ? 'Emergencia Anulada' : 'Seguimiento finalizado');
          combinedEvents.add({
            'timestamp': ts,
            'message': msg,
            'status': resolvedAt != null ? 'resolved' : 'cancelled',
            'source': 'system',
          });
        }

        // Añadir logs detallados
        combinedEvents.addAll(logs);
        
        // 3. Ordenar cronológicamente
        combinedEvents.sort((a, b) {
          final tA = (a['timestamp'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
          final tB = (b['timestamp'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
          return tA.compareTo(tB);
        });
        
        // 4. De-duplicación inteligente
        final List<Map<String, dynamic>> finalEvents = [];
        for (var event in combinedEvents) {
          if (finalEvents.isEmpty) {
            finalEvents.add(event);
            continue;
          }
          
          final prev = finalEvents.last;
          final String currentMsg = (event['message'] ?? '').toString().toLowerCase();
          final String prevMsg = (prev['message'] ?? '').toString().toLowerCase();
          
          final curTime = (event['timestamp'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
          final prevTime = (prev['timestamp'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
          
          // Si el mensaje es idéntico y ocurrió en un margen de 5 segundos, es un duplicado
          bool isDuplicate = currentMsg == prevMsg && (curTime - prevTime).abs() < 5000;
          
          // Caso especial: si el mensaje contiene "activada" y el anterior también, filtrar
          if (currentMsg.contains('activada') && prevMsg.contains('activada')) {
            isDuplicate = true;
          }

          if (!isDuplicate) {
            finalEvents.add(event);
          }
        }

        if (finalEvents.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text('Iniciando seguimiento...', style: TextStyle(color: Colors.white38, fontSize: 12)),
          );
        }

        return Column(
          children: List.generate(finalEvents.length, (index) {
            return _buildTimelineItem(
              finalEvents[index],
              isLast: index == finalEvents.length - 1,
            );
          }),
        );
      },
    );
  }

  Widget _buildTimelineItem(Map<String, dynamic> data, {required bool isLast}) {
    final timestamp = data['timestamp'] as Timestamp?;
    final timeStr = timestamp != null ? DateFormat('hh:mm a').format(timestamp.toDate()) : '--:--';
    final message = data['message'] ?? '';
    final status = data['status'] ?? '';
    
    // Determinar icono y color según el estado o tipo
    IconData icon = Icons.circle;
    Color color = AppTheme.blue400;
    String? subtitle;
    
    if (status == 'activated') {
      icon = Icons.warning_amber_rounded;
      color = AppTheme.red600;
    } else if (status == 'attending') {
      icon = Icons.support_agent_rounded;
      color = AppTheme.cyan400;
      if (data['operator'] != null) subtitle = 'OPERADOR: @${data['operator']}';
    } else if (status == 'comment') {
      icon = Icons.chat_bubble_outline_rounded;
      color = AppTheme.blue400;
      if (data['operator'] != null) subtitle = 'GESTIÓN: @${data['operator']}';
    } else if (status == 'resolved' || status == 'cancelled') {
      icon = Icons.check_circle_outline_rounded;
      color = Colors.greenAccent;
    } else if (data['source'] == 'dashboard') {
      icon = Icons.support_agent_rounded;
      color = AppTheme.cyan400;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Línea y Punto
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: color.withOpacity(0.4), blurRadius: 8, spreadRadius: 2),
                  ],
                ),
                child: Center(
                  child: Icon(icon, color: Colors.white, size: 14),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: Colors.white10,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 20),
          // Contenido
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          message.toUpperCase(),
                          style: TextStyle(
                            color: color,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Text(
                        timeStr,
                        style: const TextStyle(color: Colors.white24, fontSize: 10),
                      ),
                    ],
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 10, letterSpacing: 1),
                    ),
                  ],
                  if (data['source'] == 'dashboard' && subtitle == null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'CENTRO DE COMANDO',
                      style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 10, letterSpacing: 1),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusHeader(String status, bool isResolved) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: (isResolved ? Colors.greenAccent : AppTheme.red600).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (isResolved ? Colors.greenAccent : AppTheme.red600).withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isResolved ? Icons.check_circle_outline : Icons.warning_amber_rounded,
            color: isResolved ? Colors.greenAccent : AppTheme.red600,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            status.toUpperCase().replaceAll('_', ' '),
            style: TextStyle(
              color: isResolved ? Colors.greenAccent : AppTheme.red600,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection({
    required IconData icon,
    required String title,
    required String content,
    String? subtitle,
    String? extra,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppTheme.blue400, size: 16),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.3),
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          content,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 13,
            ),
          ),
        ],
        if (extra != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              extra,
              style: TextStyle(
                color: AppTheme.cyan400.withValues(alpha: 0.8),
                fontSize: 11,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
