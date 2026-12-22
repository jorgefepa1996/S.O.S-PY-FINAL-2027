import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../firebase_options.dart';

/// Script para limpiar las emergencias "huérfanas" (sin documento padre).
Future<void> cleanLoopEmergencies() async {
  print('🧹 Iniciando limpieza selectiva de registros HUÉRFANOS...');
  
  final firestore = FirebaseFirestore.instance;
  
  // Rango del evento: 06:03 a 06:06 (Hora local -03:00)
  final start = DateTime(2026, 3, 25, 6, 3).toUtc();
  final end = DateTime(2026, 3, 25, 6, 6).toUtc();

  final batch = firestore.batch();
  int count = 0;

  Future<void> commitIfNeeded() async {
    if (count >= 450) {
      print('💾 Committing batch ($count docs)...');
      await batch.commit();
      count = 0;
    }
  }

  // 1. Limpiar sms_logs huérfanos
  print('🔎 Buscando sms_logs sin padre...');
  try {
    final smsGroup = await firestore.collectionGroup('sms_logs').get();

    for (var doc in smsGroup.docs) {
      // Verificar si el padre existe
      final parentRef = doc.reference.parent.parent!;
      final parentSnapshot = await parentRef.get();
      
      if (!parentSnapshot.exists) {
        // Es un huérfano. Verificamos su campo lastUpdate
        final timestamp = doc.get('lastUpdate');
        if (timestamp is Timestamp) {
          final date = timestamp.toDate();
          if (date.isAfter(start) && date.isBefore(end)) {
            batch.delete(doc.reference);
            // También tratamos de borrar el padre "fantasma"
            batch.delete(parentRef);
            count += 2;
            await commitIfNeeded();
          }
        }
      }
    }
  } catch (e) {
    print('⚠️ Error en Collection Group sms_logs: $e');
  }

  // 2. Limpiar logs huérfanos
  print('🔎 Buscando logs sin padre...');
  try {
    final logsGroup = await firestore.collectionGroup('logs').get();

    for (var doc in logsGroup.docs) {
      final parentRef = doc.reference.parent.parent!;
      final parentSnapshot = await parentRef.get();
      
      if (!parentSnapshot.exists) {
        final timestamp = doc.get('timestamp');
        if (timestamp is Timestamp) {
          final date = timestamp.toDate();
          if (date.isAfter(start) && date.isBefore(end)) {
            batch.delete(doc.reference);
            batch.delete(parentRef);
            count += 2;
            await commitIfNeeded();
          }
        }
      }
    }
  } catch (e) {
    print('⚠️ Error en Collection Group logs: $e');
  }

  if (count > 0) await batch.commit();
  print('✅ Limpieza de registros huérfanos completada.');
}
