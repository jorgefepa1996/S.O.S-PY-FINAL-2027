import React, { useCallback, useEffect, useState } from 'react';
import { useTheme } from '../contexts/ThemeContext';

type Backup = { filename: string; sizeBytes: number; createdAt: string };
type BackupSchedule = { enabled: boolean; intervalHours: number; retentionDays: number };
type EvidenceSnapshot = { snapshotId: string; createdAt: string; fileCount: number; totalBytes: number };
const BackupManager: React.FC = () => {
  const { isDarkMode } = useTheme();
  const [backups,setBackups] = useState<Backup[]>([]);
  const [loading,setLoading] = useState(false);
  const [creating,setCreating] = useState(false);
  const [error,setError] = useState('');
  const [notice,setNotice] = useState('');
  const [schedule,setSchedule] = useState<BackupSchedule | null>(null);
  const [evidenceSnapshots,setEvidenceSnapshots] = useState<EvidenceSnapshot[]>([]);
  const [evidenceCreating,setEvidenceCreating] = useState(false);
  const [manifestText,setManifestText] = useState('');
  const headers = () => ({ Authorization:`Bearer ${localStorage.getItem('sospyToken') || ''}`, 'Content-Type':'application/json' });
  const load = useCallback(async () => {
    setLoading(true); setError('');
    try {
      const [dbResponse,evidenceResponse]=await Promise.all([fetch('/api/system/backups',{headers:headers()}),fetch('/api/system/backups/evidence',{headers:headers()})]);
      const [dbData,evidenceData]=await Promise.all([dbResponse.json().catch(()=>({})),evidenceResponse.json().catch(()=>({}))]);
      if(!dbResponse.ok)throw new Error(dbData.error||'No se pudieron consultar los respaldos');
      if(!evidenceResponse.ok)throw new Error(evidenceData.error||'No se pudieron consultar los respaldos de evidencias');
      setBackups(Array.isArray(dbData.backups)?dbData.backups:[]); setEvidenceSnapshots(Array.isArray(evidenceData.snapshots)?evidenceData.snapshots:[]); setSchedule(dbData.schedule || evidenceData.schedule || null);
    }
    catch(err){setError(err instanceof Error?err.message:'Error consultando respaldos');}
    finally{setLoading(false);}
  }, []);
  useEffect(()=>{void load();},[load]);
  const createBackup = async () => {
    if(creating)return; setCreating(true); setError(''); setNotice('');
    try { const response=await fetch('/api/system/backups',{method:'POST',headers:headers(),body:JSON.stringify({})}); const data=await response.json().catch(()=>({})); if(!response.ok)throw new Error(data.error||'No se pudo crear el respaldo'); setNotice(`Respaldo creado: ${data.filename}`); await load(); }
    catch(err){setError(err instanceof Error?err.message:'Error creando respaldo');}
    finally{setCreating(false);}
  };
  const createEvidenceBackup = async () => {
    if(evidenceCreating)return; setEvidenceCreating(true); setError(''); setNotice('');
    try { const response=await fetch('/api/system/backups/evidence',{method:'POST',headers:headers(),body:JSON.stringify({})}); const data=await response.json().catch(()=>({})); if(!response.ok)throw new Error(data.error||'No se pudo respaldar el volumen de evidencias'); setNotice(`Copia de evidencias creada: ${data.snapshotId} · ${data.fileCount} archivos`); await load(); }
    catch(err){setError(err instanceof Error?err.message:'Error creando respaldo de evidencias');}
    finally{setEvidenceCreating(false);}
  };
  const viewEvidenceManifest = async (snapshot:EvidenceSnapshot) => {
    try { const response=await fetch(`/api/system/backups/evidence/${encodeURIComponent(snapshot.snapshotId)}/manifest`,{headers:headers()}); const data=await response.json().catch(()=>({})); if(!response.ok)throw new Error(data.error||'No se pudo leer el manifiesto'); setManifestText(JSON.stringify(data.manifest,null,2)); }
    catch(err){setError(err instanceof Error?err.message:'Error consultando manifiesto');}
  };

  const download = async (backup:Backup) => {
    try { const response=await fetch(`/api/system/backups/${encodeURIComponent(backup.filename)}/download`,{headers:headers()}); if(!response.ok)throw new Error('No se pudo descargar el respaldo'); const blob=await response.blob(); const url=window.URL.createObjectURL(blob); const link=document.createElement('a'); link.href=url; link.download=backup.filename; document.body.appendChild(link); link.click(); link.remove(); window.URL.revokeObjectURL(url); }
    catch(err){setError(err instanceof Error?err.message:'Error descargando respaldo');}
  };
  const panel=isDarkMode?'bg-slate-900/70 border-white/10 text-white':'bg-white border-slate-200 text-slate-900';
  return <div className="h-full overflow-y-auto p-4 sm:p-6 space-y-5"><section className={`rounded-2xl border p-5 ${panel}`}><h1 className="text-xl font-black">Copias de seguridad</h1><p className="mt-2 text-sm opacity-70">Crea y descarga respaldos consistentes de la base SQLite. El acceso está limitado al administrador del sistema.</p>{schedule && <p className="mt-3 text-xs opacity-70">Respaldo automático: {schedule.enabled ? `cada ${schedule.intervalHours} horas` : 'desactivado'} · Retención: {schedule.retentionDays} días.</p>}<div className="mt-4 rounded-xl border border-amber-500/30 bg-amber-500/10 p-3 text-xs text-amber-600 dark:text-amber-300">Este respaldo contiene la base de datos, pero no los archivos de evidencia almacenados en el volumen privado. Ese volumen necesita un plan de respaldo independiente.</div><div className="mt-4 flex gap-2"><button onClick={createBackup} disabled={creating} className="rounded-xl bg-blue-600 px-5 py-3 text-sm font-bold text-white disabled:opacity-40">{creating?'Creando respaldo…':'Crear respaldo ahora'}</button><button onClick={()=>void load()} disabled={loading} className={`rounded-xl border px-4 py-3 text-sm ${isDarkMode?'border-white/15':'border-slate-300'}`}>Actualizar</button></div>{notice&&<p role="status" className="mt-3 text-sm text-emerald-500">{notice}</p>}{error&&<p role="alert" className="mt-3 text-sm text-red-500">{error}</p>}</section><section className={`rounded-2xl border p-5 ${panel}`}><div className="flex justify-between items-center"><h2 className="font-bold">Respaldos disponibles</h2><span className="text-xs opacity-60">{backups.length}</span></div>{loading&&<p className="mt-3 text-xs opacity-60">Consultando…</p>}{!loading&&backups.length===0&&<p className="mt-4 text-sm opacity-60">Todavía no hay respaldos.</p>}<div className="mt-3 space-y-2">{backups.map((backup:Backup)=><div key={backup.filename} className={`rounded-xl border p-3 flex flex-wrap items-center justify-between gap-3 ${isDarkMode?'border-white/10 bg-black/10':'border-slate-200 bg-slate-50'}`}><div className="min-w-0"><div className="font-mono text-xs break-all">{backup.filename}</div><div className="text-xs opacity-60">{new Date(backup.createdAt).toLocaleString('es-PY')} · {(backup.sizeBytes/1048576).toFixed(2)} MB</div></div><button onClick={()=>download(backup)} className="rounded-lg border border-emerald-500/50 px-3 py-2 text-xs font-bold text-emerald-500">Descargar</button></div>)}</div></section><section className={`rounded-2xl border p-5 ${panel}`}><div className="flex flex-wrap justify-between items-center gap-3"><div><h2 className="font-bold">Respaldos de evidencias audio/video</h2><p className="mt-1 text-xs opacity-60">Copias del volumen privado, con manifiesto SHA-256.</p></div><button onClick={createEvidenceBackup} disabled={evidenceCreating} className="rounded-xl bg-blue-600 px-4 py-2.5 text-xs font-bold text-white disabled:opacity-40">{evidenceCreating?'Copiando evidencias…':'Crear copia de evidencias'}</button></div>{evidenceSnapshots.length===0?<p className="mt-4 text-sm opacity-60">Todavía no hay snapshots de evidencias.</p>:<div className="mt-3 space-y-2">{evidenceSnapshots.map((snapshot:EvidenceSnapshot)=><div key={snapshot.snapshotId} className={`rounded-xl border p-3 flex flex-wrap items-center justify-between gap-3 ${isDarkMode?'border-white/10 bg-black/10':'border-slate-200 bg-slate-50'}`}><div className="min-w-0"><div className="font-mono text-xs break-all">{snapshot.snapshotId}</div><div className="text-xs opacity-60">{new Date(snapshot.createdAt).toLocaleString('es-PY')} · {snapshot.fileCount} archivos · {(snapshot.totalBytes/1048576).toFixed(2)} MB</div></div><button onClick={()=>viewEvidenceManifest(snapshot)} className="rounded-lg border border-blue-500/50 px-3 py-2 text-xs font-bold text-blue-500">Ver manifiesto</button></div>)}</div>}{manifestText&&<pre className={`mt-4 max-h-64 overflow-auto rounded-xl p-3 text-[10px] ${isDarkMode?'bg-black/30':'bg-slate-100'}`}>{manifestText}</pre>}</section></div>;
};
export default BackupManager;
