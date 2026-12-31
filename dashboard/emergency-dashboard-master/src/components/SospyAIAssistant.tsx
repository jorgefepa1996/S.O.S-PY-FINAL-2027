import React, { useEffect, useRef, useState } from 'react';
import { useTheme } from '../contexts/ThemeContext';
import { useUser } from '../contexts/UserContext';

type Source = { id: string; type: string; label: string; observedAt?: string | null; freshness?: 'fresh' | 'recent' | 'stale' | 'unknown' | 'future'; ageSeconds?: number | null };
type AssistantResult = { answer: string; status: 'grounded' | 'insufficient_data' | 'not_connected'; sources: Source[]; recommendedActions: string[]; requiresHumanReview: boolean; model?: string };
type Message = { role: 'user' | 'assistant'; text: string; result?: AssistantResult };

const statusLabel = (status: AssistantResult['status']) => ({ grounded: 'Con fuentes operacionales', insufficient_data: 'Información insuficiente', not_connected: 'Fuente no conectada' }[status]);
const freshnessLabel = (source: Source) => {
  const age = source.ageSeconds == null ? '' : ` · hace ${source.ageSeconds}s`;
  switch(source.freshness) {
    case 'fresh': return `Actualización reciente${age}`;
    case 'recent': return `Dato reciente${age}`;
    case 'stale': return `Dato antiguo${age}`;
    case 'future': return 'Fecha futura no confiable';
    default: return 'Fecha de actualización desconocida';
  }
};

const SospyAIAssistant: React.FC = () => {
  const { isDarkMode } = useTheme();
  const { currentUser } = useUser();
  const [question, setQuestion] = useState('');
  const [messages, setMessages] = useState<Message[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [recording, setRecording] = useState(false);
  const [recordingSeconds, setRecordingSeconds] = useState(0);
  const [audioBlob, setAudioBlob] = useState<Blob | null>(null);
  const [transcribing, setTranscribing] = useState(false);
  const [voiceNotice, setVoiceNotice] = useState('');
  const [speaking, setSpeaking] = useState(false);
  const recorderRef = useRef<MediaRecorder | null>(null);
  const streamRef = useRef<MediaStream | null>(null);
  const chunksRef = useRef<BlobPart[]>([]);
  const timerRef = useRef<number | null>(null);

  const sendQuestion = async (event: React.FormEvent) => {
    event.preventDefault();
    const clean = question.trim();
    if (!clean || loading) return;
    setMessages((current: Message[]) => [...current, { role: 'user', text: clean }]);
    setQuestion(''); setLoading(true); setError('');
    try {
      const token = localStorage.getItem('sospyToken') || '';
      const response = await fetch('/api/ai/assist', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({ question: clean })
      });
      const data = await response.json().catch(() => ({}));
      if (!response.ok) throw new Error(data.error || 'No se pudo consultar S.O.S.PY AI');
      setMessages((current: Message[]) => [...current, { role: 'assistant', text: data.answer || 'No se recibió respuesta.', result: data as AssistantResult }]);
    } catch (err) { setError(err instanceof Error ? err.message : 'Error de comunicación'); }
    finally { setLoading(false); }
  };

  const stopVoiceRecording = () => {
    if (recorderRef.current && recorderRef.current.state !== 'inactive') recorderRef.current.stop();
  };

  const startVoiceRecording = async () => {
    setError(''); setVoiceNotice(''); setAudioBlob(null); setRecordingSeconds(0);
    try {
      if (!navigator.mediaDevices?.getUserMedia || typeof MediaRecorder === 'undefined') throw new Error('Este navegador no permite grabación de voz.');
      const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
      streamRef.current = stream;
      const mimeType = MediaRecorder.isTypeSupported('audio/webm;codecs=opus') ? 'audio/webm;codecs=opus' : (MediaRecorder.isTypeSupported('audio/mp4') ? 'audio/mp4' : '');
      const recorder = new MediaRecorder(stream, mimeType ? { mimeType } : undefined);
      recorderRef.current = recorder; chunksRef.current = [];
      recorder.ondataavailable = (event: BlobEvent) => { if (event.data.size > 0) chunksRef.current.push(event.data); };
      recorder.onerror = () => setError('Se produjo un error durante la grabación.');
      recorder.onstop = () => {
        const blob = new Blob(chunksRef.current, { type: recorder.mimeType || 'audio/webm' });
        setAudioBlob(blob); setRecording(false);
        stream.getTracks().forEach((track: MediaStreamTrack) => track.stop()); streamRef.current = null;
        if (timerRef.current !== null) window.clearInterval(timerRef.current);
        timerRef.current = null;
        setVoiceNotice(blob.size > 20 * 1024 * 1024 ? 'El audio supera 20 MB. Grabá una consulta más corta.' : 'Audio capturado en memoria. Revisá antes de enviarlo a transcripción.');
      };
      recorder.start(250); setRecording(true);
      timerRef.current = window.setInterval(() => setRecordingSeconds((seconds: number) => {
        if (seconds >= 29) { stopVoiceRecording(); return 30; }
        return seconds + 1;
      }), 1000);
    } catch (err) { setError(err instanceof Error ? err.message : 'No se pudo acceder al micrófono.'); streamRef.current?.getTracks().forEach((track: MediaStreamTrack) => track.stop()); streamRef.current = null; }
  };

  const transcribeVoice = async () => {
    if (!audioBlob || transcribing) return;
    if (audioBlob.size > 20 * 1024 * 1024) { setError('El audio supera el límite de 20 MB.'); return; }
    setTranscribing(true); setError(''); setVoiceNotice('Enviando audio para transcripción; no se guardará en S.O.S.PY.');
    try {
      const token = localStorage.getItem('sospyToken') || '';
      const mimeType = audioBlob.type.split(';')[0] || 'audio/webm';
      const response = await fetch('/api/ai/transcribe', { method:'POST', headers:{ Authorization:`Bearer ${token}`, 'Content-Type':mimeType }, body:audioBlob });
      const data = await response.json().catch(() => ({}));
      if (!response.ok) throw new Error(data.error || 'No se pudo transcribir el audio');
      setQuestion(data.text || '');
      setVoiceNotice(data.note || 'Transcripción lista. Revisá el texto antes de enviarlo.');
      setAudioBlob(null);
    } catch (err) { setError(err instanceof Error ? err.message : 'Error de transcripción'); setVoiceNotice('El audio no se guardó en S.O.S.PY. Podés intentar nuevamente.'); }
    finally { setTranscribing(false); }
  };

  const speakAnswer = (text: string) => {
    if (!('speechSynthesis' in window)) { setError('Este navegador no ofrece lectura de voz.'); return; }
    window.speechSynthesis.cancel();
    const utterance = new SpeechSynthesisUtterance(text);
    utterance.lang = 'es-PY';
    utterance.onstart = () => setSpeaking(true);
    utterance.onend = () => setSpeaking(false);
    utterance.onerror = () => setSpeaking(false);
    window.speechSynthesis.speak(utterance);
  };

  useEffect(() => () => {
    if (timerRef.current !== null) window.clearInterval(timerRef.current);
    if (recorderRef.current && recorderRef.current.state !== 'inactive') { recorderRef.current.onstop = null; recorderRef.current.stop(); }
    streamRef.current?.getTracks().forEach((track: MediaStreamTrack) => track.stop());
    if ('speechSynthesis' in window) window.speechSynthesis.cancel();
  }, []);

  const panel = isDarkMode ? 'bg-slate-900/70 border-white/10 text-white' : 'bg-white/80 border-slate-200 text-slate-900';
  const bubble = (role: Message['role']) => role === 'user'
    ? (isDarkMode ? 'bg-blue-600/25 border-blue-500/30' : 'bg-blue-50 border-blue-200')
    : (isDarkMode ? 'bg-slate-800/80 border-white/10' : 'bg-slate-50 border-slate-200');

  return (
    <div className="h-full overflow-y-auto p-4 sm:p-6 space-y-5">
      <div className={`rounded-2xl border p-5 ${panel}`}>
        <div className="flex items-center gap-3"><span className="text-3xl">🧠</span><div><h1 className="text-xl font-black">S.O.S.PY AI</h1><p className="text-xs opacity-65">Asistencia operacional para funcionarios autorizados</p></div></div>
        <p className="mt-4 text-sm opacity-80">Consulta el estado de emergencias y móviles registrados en S.O.S.PY. Las respuestas identifican sus fuentes y pueden indicar cuándo falta información.</p>
        <div className="mt-3 rounded-xl border border-amber-500/30 bg-amber-500/10 p-3 text-xs text-amber-600 dark:text-amber-300">La IA no decide despachos, detenciones ni cierres. Toda sugerencia requiere revisión humana. Esta versión no consulta registros policiales externos, órdenes de captura ni sistemas biométricos.</div>
      </div>

      <div className={`rounded-2xl border p-4 sm:p-5 min-h-[280px] space-y-4 ${panel}`}>
        {messages.length === 0 && <div className="py-10 text-center opacity-55"><div className="text-4xl mb-3">💬</div><p className="font-semibold">¿En qué puedo ayudar?</p><p className="text-xs mt-1">Ejemplo: “Resumí las emergencias activas y los móviles disponibles”.</p></div>}
        {messages.map((message: Message, index: number) => (
          <div key={index} className={`rounded-xl border p-4 ${bubble(message.role)}`}>
            <div className="text-[10px] uppercase tracking-widest font-bold opacity-55 mb-2">{message.role === 'user' ? `${currentUser?.firstName || 'Funcionario'}` : 'S.O.S.PY AI'}</div>
            <p className="text-sm whitespace-pre-wrap leading-relaxed">{message.text}</p>
            {message.role === 'assistant' && <button type="button" onClick={() => speakAnswer(message.text)} className="mt-2 text-xs font-bold text-blue-500">🔊 Escuchar respuesta</button>}
            {message.result && <div className="mt-4 space-y-3">
              <div className="text-[10px] font-bold uppercase tracking-wider opacity-70">{statusLabel(message.result.status)}</div>
              {message.result.sources?.length > 0 && <div><div className="text-[10px] uppercase opacity-55 mb-1">Fuentes consultadas</div><ul className="space-y-1">{message.result.sources.map((source: Source) => <li key={source.id} className="text-xs opacity-75">• {source.label}{source.observedAt ? ` · ${new Date(source.observedAt).toLocaleString('es-PY')}` : ''} · {freshnessLabel(source)}</li>)}</ul></div>}
              {message.result.recommendedActions?.length > 0 && <div><div className="text-[10px] uppercase opacity-55 mb-1">Sugerencias para revisión</div><ul className="space-y-1">{message.result.recommendedActions.map((item: string, i: number) => <li key={i} className="text-xs">• {item}</li>)}</ul></div>}
              <div className="text-[10px] text-amber-500">Revisión humana obligatoria</div>
            </div>}
          </div>
        ))}
        {loading && <div className="text-sm opacity-60 animate-pulse">S.O.S.PY AI está analizando el contexto autorizado…</div>}
        {error && <div role="alert" className="text-sm text-red-500">{error}</div>}
      </div>

      <form onSubmit={sendQuestion} className={`rounded-2xl border p-3 flex flex-col gap-3 ${panel}`}>
        <div className="flex flex-wrap items-center gap-2">
          {!recording && <button type="button" onClick={startVoiceRecording} disabled={loading || transcribing} className="rounded-lg border border-blue-500/40 px-3 py-2 text-xs font-bold text-blue-500">🎙️ Hablar</button>}
          {recording && <button type="button" onClick={stopVoiceRecording} className="rounded-lg border border-red-500/40 px-3 py-2 text-xs font-bold text-red-500">⏹ Detener · {recordingSeconds}s / 30s</button>}
          {audioBlob && !recording && <><button type="button" onClick={transcribeVoice} disabled={transcribing || audioBlob.size > 20*1024*1024} className="rounded-lg bg-blue-600 px-3 py-2 text-xs font-bold text-white disabled:opacity-40">{transcribing ? 'Transcribiendo…' : 'Transcribir audio'}</button><button type="button" onClick={()=>{setAudioBlob(null);setVoiceNotice('Audio descartado.');}} className="text-xs opacity-60">Descartar</button></>}
          {speaking && <button type="button" onClick={()=>{window.speechSynthesis.cancel();setSpeaking(false);}} className="text-xs text-red-500">Detener voz</button>}
        </div>
        {voiceNotice && <p className="text-xs text-amber-500">{voiceNotice}</p>}
        <p className="text-[10px] opacity-50">La grabación solo inicia cuando pulsás “Hablar”. Al elegir “Transcribir audio”, el audio se envía al proveedor externo para convertirlo en texto; no se almacena en S.O.S.PY. No pronuncies nombres, cédulas, teléfonos ni matrículas. Revisá la transcripción antes de consultar.</p>
        <textarea value={question} onChange={(event: React.ChangeEvent<HTMLTextAreaElement>) => setQuestion(event.target.value)} maxLength={1000} rows={3} placeholder="Escribí tu consulta operacional…" className={`w-full resize-y bg-transparent outline-none text-sm p-2 ${isDarkMode ? 'placeholder:text-slate-500' : 'placeholder:text-slate-400'}`} />
        <div className="flex items-center justify-between gap-3"><span className="text-[10px] opacity-50">{question.length}/1000 · No ingreses datos personales innecesarios.</span><button type="submit" disabled={loading || question.trim().length < 4} className="rounded-xl bg-blue-600 hover:bg-blue-500 disabled:opacity-40 text-white px-5 py-2.5 text-sm font-bold">Consultar</button></div>
      </form>
    </div>
  );
};

export default SospyAIAssistant;
