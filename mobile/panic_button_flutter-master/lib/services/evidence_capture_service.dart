import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'storage_service.dart';

class EvidenceCaptureState {
  final bool recording;
  final String mode;
  final String? emergencyId;
  final DateTime? startedAt;
  final String? error;
  final CameraController? cameraController;
  const EvidenceCaptureState({this.recording=false,this.mode='none',this.emergencyId,this.startedAt,this.error,this.cameraController});
}

class EvidenceCaptureService {
  EvidenceCaptureService._();
  static final EvidenceCaptureService instance = EvidenceCaptureService._();
  final ValueNotifier<EvidenceCaptureState> state = ValueNotifier(const EvidenceCaptureState());
  final StorageService _storage = StorageService();
  CameraController? _camera;
  AudioRecorder? _audioRecorder;
  String? _filePath;
  bool _stopping = false;

  Future<void> recoverInterruptedCapture() async {
    final active = _storage.activeEvidence;
    if (active == null) return;
    final path = active['path']?.toString();
    var recovered = false;
    if (path != null && await File(path).exists()) {
      final record = Map<String, dynamic>.from(active)
        ..['clientEvidenceId'] = active['clientEvidenceId'] ?? 'local_${DateTime.now().microsecondsSinceEpoch}'
        ..['status'] = 'interrupted'
        ..['stoppedAt'] = DateTime.now().toUtc().toIso8601String()
        ..['uploadConsent'] = 'ask'
        ..['stopReason'] = 'app_restarted';
      record['sizeBytes'] = await File(path).length();
      await _storage.saveEvidenceFile(record);
      recovered = true;
    }
    await _storage.saveActiveEvidence(null);
    state.value = recovered ? const EvidenceCaptureState(error: 'Se recuperó una grabación interrumpida; revisá el archivo local.') : const EvidenceCaptureState();
  }

  Future<void> start(String emergencyId, String mode) async {
    if (mode == 'none') return;
    if (!{'audio','video','audio_video'}.contains(mode)) return;
    if (state.value.recording) return;
    try {
      final needsCamera = mode == 'video' || mode == 'audio_video';
      final needsMicrophone = mode == 'audio' || mode == 'audio_video';
      if (needsCamera && !(await Permission.camera.status).isGranted) throw Exception('Permiso de cámara no concedido; configurá evidencias antes de activar SOS');
      if (needsMicrophone && !(await Permission.microphone.status).isGranted) throw Exception('Permiso de micrófono no concedido; configurá evidencias antes de activar SOS');

      final appDir = await getApplicationSupportDirectory();
      final evidenceDir = Directory('${appDir.path}/sospy_evidence/$emergencyId');
      await evidenceDir.create(recursive: true);
      final startedAt = DateTime.now().toUtc();
      final extension = mode == 'audio' ? 'm4a' : 'mp4';
      _filePath = '${evidenceDir.path}/evidence_${startedAt.millisecondsSinceEpoch}.$extension';

      if (mode == 'audio') {
        _audioRecorder = AudioRecorder();
        if (!await _audioRecorder!.hasPermission()) throw Exception('No se pudo habilitar el micrófono');
        await _audioRecorder!.start(const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000, sampleRate: 44100), path: _filePath!);
      } else {
        final cameras = await availableCameras();
        if (cameras.isEmpty) throw Exception('No se encontró una cámara disponible');
        final selected = cameras.firstWhere((camera) => camera.lensDirection == CameraLensDirection.back, orElse: () => cameras.first);
        _camera = CameraController(selected, ResolutionPreset.medium, enableAudio: mode == 'audio_video');
        await _camera!.initialize();
        await _camera!.startVideoRecording();
      }

      await _storage.saveActiveEvidence({'emergencyId':emergencyId,'userUid':FirebaseAuth.instance.currentUser?.uid,'mode':mode,'path':_filePath,'startedAt':startedAt.toIso8601String(),'status':'recording'});
      state.value = EvidenceCaptureState(recording:true,mode:mode,emergencyId:emergencyId,startedAt:startedAt,cameraController:_camera);
    } catch (error) {
      await _disposeCaptureResources();
      state.value = EvidenceCaptureState(recording:false,mode:mode,emergencyId:emergencyId,error:error.toString());
    }
  }

  Future<Map<String, dynamic>?> stop({String reason='user_stop'}) async {
    if (_stopping) return null;
    _stopping = true;
    final current = state.value;
    try {
      if (!current.recording || _filePath == null) return null;
      String? savedPath;
      if (_camera != null && _camera!.value.isRecordingVideo) {
        final capturedFile = await _camera!.stopVideoRecording();
        final destination = File(_filePath!);
        if (capturedFile.path != destination.path) {
          await File(capturedFile.path).copy(destination.path);
          try { await File(capturedFile.path).delete(); } catch (_) {}
        }
        savedPath = destination.path;
      } else if (_audioRecorder != null && await _audioRecorder!.isRecording()) {
        savedPath = await _audioRecorder!.stop();
      }
      if (savedPath == null || !await File(savedPath).exists()) throw Exception('No se pudo guardar el archivo de evidencia');
      final file = File(savedPath);
      final record = <String, dynamic>{
        'clientEvidenceId': 'local_${DateTime.now().microsecondsSinceEpoch}',
        'emergencyId': current.emergencyId,
        'userUid': FirebaseAuth.instance.currentUser?.uid,
        'mode': current.mode,
        'path': savedPath,
        'startedAt': current.startedAt?.toIso8601String(),
        'stoppedAt': DateTime.now().toUtc().toIso8601String(),
        'sizeBytes': await file.length(),
        'status': 'stored_locally',
        'uploadConsent': 'ask',
        'stopReason': reason,
      };
      await _storage.saveEvidenceFile(record);
      await _storage.saveActiveEvidence(null);
      state.value = reason == 'app_backgrounded'
          ? const EvidenceCaptureState(error: 'La captura se detuvo al pasar la aplicación a segundo plano. Reactivá la captura si la emergencia continúa.')
          : const EvidenceCaptureState();
      return record;
    } catch (error) {
      state.value = EvidenceCaptureState(recording:false,mode:current.mode,emergencyId:current.emergencyId,error:error.toString());
      return null;
    } finally {
      await _disposeCaptureResources();
      _stopping = false;
    }
  }

  Future<void> _disposeCaptureResources() async {
    try { await _camera?.dispose(); } catch (_) {}
    _camera = null;
    try { await _audioRecorder?.dispose(); } catch (_) {}
    _audioRecorder = null;
    _filePath = null;
  }
}
