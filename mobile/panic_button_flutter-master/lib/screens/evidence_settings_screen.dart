import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import '../widgets/command_center_background.dart';

class EvidenceSettingsScreen extends StatefulWidget {
  const EvidenceSettingsScreen({super.key});
  @override State<EvidenceSettingsScreen> createState()=>_EvidenceSettingsScreenState();
}

class _EvidenceSettingsScreenState extends State<EvidenceSettingsScreen> {
  final storage=StorageService();
  late String mode;
  bool saving=false;
  @override void initState(){super.initState();mode=storage.evidenceMode;}
  Future<void> save(String value) async {
    setState(()=>saving=true);
    if (value == 'video' || value == 'audio_video') {
      final camera = await Permission.camera.request();
      if (!camera.isGranted) { if(mounted){setState(()=>saving=false);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('No se concedió permiso de cámara; la preferencia no fue cambiada.')));} return; }
    }
    if (value == 'audio' || value == 'audio_video') {
      final microphone = await Permission.microphone.request();
      if (!microphone.isGranted) { if(mounted){setState(()=>saving=false);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('No se concedió permiso de micrófono; la preferencia no fue cambiada.')));} return; }
    }
    await storage.saveEvidenceMode(value);
    if(!mounted)return;
    setState(() { mode=value; saving=false; });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Preferencia de evidencia guardada.')));
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('EVIDENCIAS DE EMERGENCIA')),body:CommandCenterBackground(child:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[
    const Text('Antes de una emergencia, elegí qué tipo de evidencia querés registrar. La captura comienza cuando activás el botón SOS y continúa mientras la aplicación permanece en primer plano, hasta que la detengas o cierres la emergencia. Android puede detenerla al pasar la app a segundo plano; el archivo se conserva localmente.',style:TextStyle(color:Colors.white70,height:1.5)),
    const SizedBox(height:18),
    _option('none','Sin captura','No se activa cámara ni micrófono.',Icons.block),
    _option('audio','Solo audio','Graba audio desde el inicio de la emergencia.',Icons.mic),
    _option('video','Solo video','Graba video sin habilitar audio.',Icons.videocam),
    _option('audio_video','Audio y video','Graba video con audio del micrófono.',Icons.camera_alt),
    const SizedBox(height:18),
    Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:Colors.white.withOpacity(.05),borderRadius:BorderRadius.circular(14),border:Border.all(color:Colors.white12)),child:const Text('Privacidad: la app muestra un indicador de grabación. Los archivos se guardan primero en el teléfono. La carga al centro de monitoreo requiere una confirmación posterior; no se suben automáticamente.',style:TextStyle(color:Colors.white70,fontSize:12,height:1.5))),
    if(saving)const Padding(padding:EdgeInsets.all(16),child:Center(child:CircularProgressIndicator(color:AppTheme.cyan400))),
  ]))));
  Widget _option(String value,String title,String subtitle,IconData icon)=>Card(color:mode==value?AppTheme.cyan400.withOpacity(.12):Colors.white.withOpacity(.04),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16),side:BorderSide(color:mode==value?AppTheme.cyan400:Colors.white12)),child:RadioListTile<String>(value:value,groupValue:mode,onChanged:saving?null:(v){if(v!=null)save(v);},activeColor:AppTheme.cyan400,title:Text(title,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),subtitle:Text(subtitle,style:const TextStyle(color:Colors.white60,fontSize:12)),secondary:Icon(icon,color:AppTheme.cyan400)));
}
