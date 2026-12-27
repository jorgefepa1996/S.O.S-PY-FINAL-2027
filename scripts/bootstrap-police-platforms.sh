#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP="$ROOT/mobile/police_response_app"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
command -v flutter >/dev/null 2>&1 || { echo 'ERROR: Flutter SDK no está instalado o no está en PATH.' >&2; exit 2; }
if [[ -d "$APP/android" || -d "$APP/ios" ]]; then
  echo "ERROR: Ya existe android/ o ios/ en $APP. No se sobrescribirá ninguna plataforma." >&2
  exit 3
fi
flutter create --project-name sospy_police_response --org py.sospy --platforms android,ios --android-language kotlin --ios-language swift --no-pub "$TMP/sospy_police_response"
cp -a "$TMP/sospy_police_response/android" "$APP/android"
cp -a "$TMP/sospy_police_response/ios" "$APP/ios"
python3 - "$APP" <<'PYCODE'
from pathlib import Path
import sys
app=Path(sys.argv[1])
manifest=app/'android/app/src/main/AndroidManifest.xml'
s=manifest.read_text()
if 'xmlns:tools=' not in s:
    s=s.replace('<manifest', '<manifest xmlns:tools="http://schemas.android.com/tools"', 1)
perms='\n'.join([
'    <uses-permission android:name="android.permission.INTERNET" />',
'    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />',
'    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />',
'    <uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION" />',
'    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />',
'    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_LOCATION" />',
'    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />',
'    <uses-permission android:name="android.permission.WAKE_LOCK" />'])+'\n'
s=s.replace('<application',perms+'    <application',1)
s=s.replace('android:label="sospy_police_response"','android:label="S.O.S.PY Policía"')
s=s.replace('<application\n','<application\n        android:allowBackup="false"\n        android:fullBackupContent="false"\n',1)
service='\n        <service android:name="id.flutter.flutter_background_service.BackgroundService" android:enabled="true" android:exported="false" android:stopWithTask="false" android:foregroundServiceType="location" tools:replace="android:exported" />\n'
s=s.replace('</application>',service+'    </application>')
manifest.write_text(s)
plist=app/'ios/Runner/Info.plist'
s=plist.read_text()
entries='\t<key>NSLocationWhenInUseUsageDescription</key>\n\t<string>La ubicación se comparte con el centro institucional durante el servicio policial autorizado.</string>\n\t<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>\n\t<string>La ubicación puede actualizarse durante el servicio cuando el agente active el seguimiento institucional y el sistema lo permita.</string>\n\t<key>UIBackgroundModes</key>\n\t<array>\n\t\t<string>location</string>\n\t\t<string>remote-notification</string>\n\t</array>\n'
s=s.replace('</dict>\n</plist>',entries+'</dict>\n</plist>')
s=s.replace('<string>sospy_police_response</string>','<string>S.O.S.PY Policía</string>',1)
plist.write_text(s)

# flutter_local_notifications requiere Java core library desugaring en Android.
gradle_kts=app/'android/app/build.gradle.kts'
gradle_groovy=app/'android/app/build.gradle'
if gradle_kts.exists():
    gradle=gradle_kts
    s=gradle.read_text()
    if 'isCoreLibraryDesugaringEnabled' not in s:
        import re
        s,n=re.subn(r'(compileOptions\s*\{)', r'\1\n        isCoreLibraryDesugaringEnabled = true', s, count=1)
        if n != 1:
            raise SystemExit('ERROR: No se encontró compileOptions en build.gradle.kts')
    if 'coreLibraryDesugaring(' not in s:
        import re
        dependency = '    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")'
        s,n=re.subn(r'(dependencies\s*\{)', lambda m: m.group(1) + '\n' + dependency, s, count=1)
        if n == 0:
            # Algunas plantillas Flutter omiten por completo el bloque dependencies.
            s = s.rstrip() + '\n\ndependencies {\n' + dependency + '\n}\n'
    gradle.write_text(s)
elif gradle_groovy.exists():
    gradle=gradle_groovy
    s=gradle.read_text()
    if 'coreLibraryDesugaringEnabled' not in s:
        import re
        s,n=re.subn(r'(compileOptions\s*\{)', r'\1\n        coreLibraryDesugaringEnabled true', s, count=1)
        if n != 1:
            raise SystemExit('ERROR: No se encontró compileOptions en build.gradle')
    if 'coreLibraryDesugaring ' not in s:
        import re
        s,n=re.subn(r'(dependencies\s*\{)', r'\1\n    coreLibraryDesugaring \'com.android.tools:desugar_jdk_libs:2.1.4\'', s, count=1)
        if n != 1:
            raise SystemExit('ERROR: No se encontró dependencies en build.gradle')
    gradle.write_text(s)
else:
    raise SystemExit('ERROR: No se encontró android/app/build.gradle(.kts) generado')
PYCODE
