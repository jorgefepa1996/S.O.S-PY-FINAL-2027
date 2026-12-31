import React, { createContext, useContext, useState, useEffect, ReactNode } from 'react';
import { User, UserSession, AuditLog, hasPermission } from '../types/User';
import { webSocketService } from '../services/WebSocketService';

interface UserContextType {
  currentUser: User | null;
  userSession: UserSession | null;
  users: User[];
  auditLogs: AuditLog[];
  
  // Funciones de autenticación
  login: (username: string, password: string) => Promise<boolean>;
  logout: () => void;
  
  // Funciones de gestión de usuarios
  createUser: (userData: Omit<User, 'id' | 'createdAt' | 'updatedAt'> & { password: string }) => Promise<User>;
  updateUser: (userId: string, userData: Partial<User> & { password?: string }) => Promise<User>;
  deleteUser: (userId: string) => Promise<boolean>;
  toggleUserStatus: (userId: string) => Promise<User>;
  
  // Funciones de permisos
  hasPermission: (permission: string) => boolean;
  canAccess: (resource: string) => boolean;
  
  // Funciones de auditoría
  logAction: (action: string, resource: string, details: string, success?: boolean) => void;
  getAuditLogs: (filters?: { userId?: string; dateFrom?: string; dateTo?: string }) => AuditLog[];
  
  // Estados de carga
  isLoading: boolean;
  error: string | null;
}

const UserContext = createContext<UserContextType | undefined>(undefined);

interface UserProviderProps {
  children: ReactNode;
}

export const UserProvider: React.FC<UserProviderProps> = ({ children }) => {
  const [currentUser, setCurrentUser] = useState<User | null>(null);
  const [userSession, setUserSession] = useState<UserSession | null>(null);
  const [users, setUsers] = useState<User[]>([]);
  const [auditLogs, setAuditLogs] = useState<AuditLog[]>([]);
  const [isLoading, setIsLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const apiRequest = async (path: string, options: RequestInit = {}) => {
    const token = localStorage.getItem('sospyToken') || '';
    const response = await fetch(path, { ...options, headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}`, ...(options.headers || {}) } });
    const result = await response.json().catch(() => ({}));
    if (!response.ok) throw new Error(result.error || 'Error de comunicación con el servidor');
    return result;
  };
  const refreshUsers = async () => {
    try { const result = await apiRequest('/api/users'); setUsers(result.users || []); }
    catch (e) { if (currentUser?.role === 'admin') setError(e instanceof Error ? e.message : 'No se pudieron cargar los usuarios'); }
  };
  const refreshAudit = async () => {
    try { const result = await apiRequest('/api/audit'); setAuditLogs(result.logs || []); } catch (_) { /* El rol puede no tener permiso de auditoría. */ }
  };

  // Restaurar sesión validándola siempre contra el servidor; localStorage por sí solo no autentica.
  useEffect(() => {
    const restoreSession = async () => {
      const token = localStorage.getItem('sospyToken');
      if (!token) { setIsLoading(false); return; }
      try {
        const response = await fetch('/api/auth/me', { headers: { Authorization: `Bearer ${token}` } });
        if (!response.ok) throw new Error('Sesión expirada');
        const result = await response.json();
        const user = result.user as User;
        setCurrentUser(user);
        webSocketService.reconnect();
        setUserSession({ id: 'server-session', userId: user.id, username: user.username, role: user.role, permissions: [], loginTime: new Date().toISOString(), lastActivity: new Date().toISOString(), userAgent: navigator.userAgent });
        try { const list = await fetch('/api/users', { headers: { Authorization: `Bearer ${token}` } }); if (list.ok) setUsers((await list.json()).users || []); } catch (_) {}
        try { const logs = await fetch('/api/audit', { headers: { Authorization: `Bearer ${token}` } }); if (logs.ok) setAuditLogs((await logs.json()).logs || []); } catch (_) {}
      } catch (_) {
        localStorage.removeItem('sospyToken');
        localStorage.removeItem('currentUser');
        localStorage.removeItem('userSession');
        setCurrentUser(null);
        setUserSession(null);
      } finally { setIsLoading(false); }
    };
    restoreSession();
    // Los registros de auditoría deben provenir del servidor; no generar eventos ficticios.
  }, []);

  const login = async (username: string, password: string): Promise<boolean> => {
    setIsLoading(true);
    setError(null);
    try {
      const response = await fetch('/api/auth/login', {
        method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ username: username.trim(), password })
      });
      const result = await response.json();
      if (!response.ok) throw new Error(result.error || 'No se pudo iniciar sesión');
      const user = result.user as User;
      localStorage.setItem('sospyToken', result.token);
      setCurrentUser(user);
      webSocketService.reconnect();
      setUserSession({ id: 'server-session', userId: user.id, username: user.username, role: user.role, permissions: [], loginTime: new Date().toISOString(), lastActivity: new Date().toISOString(), userAgent: navigator.userAgent });
      try { const list = await fetch('/api/users', { headers: { Authorization: `Bearer ${result.token}` } }); if (list.ok) setUsers((await list.json()).users || []); } catch (_) {}
      try { const logs = await fetch('/api/audit', { headers: { Authorization: `Bearer ${result.token}` } }); if (logs.ok) setAuditLogs((await logs.json()).logs || []); } catch (_) {}
      return true;
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Error al iniciar sesión');
      return false;
    } finally { setIsLoading(false); }
  };

  const logout = () => {
    if (currentUser) { void fetch('/api/auth/logout', { method: 'POST', headers: { Authorization: `Bearer ${localStorage.getItem('sospyToken') || ''}` } }).catch(() => undefined); }

    setCurrentUser(null);
    setUserSession(null);
    webSocketService.disconnect();
    localStorage.removeItem('sospyToken');
    localStorage.removeItem('currentUser');
    localStorage.removeItem('userSession');
  };

  const createUser = async (userData: Omit<User, 'id' | 'createdAt' | 'updatedAt'> & { password: string }): Promise<User> => {
    setIsLoading(true); setError(null);
    try {
      const result = await apiRequest('/api/users', { method: 'POST', body: JSON.stringify(userData) });
      await refreshUsers(); await refreshAudit(); return result.user as User;
    } catch (e) { setError(e instanceof Error ? e.message : 'No se pudo crear el usuario'); throw e; }
    finally { setIsLoading(false); }
  };

  const updateUser = async (userId: string, userData: Partial<User> & { password?: string }): Promise<User> => {
    setIsLoading(true); setError(null);
    try {
      const result = await apiRequest(`/api/users/${encodeURIComponent(userId)}`, { method: 'PATCH', body: JSON.stringify(userData) });
      await refreshUsers(); await refreshAudit(); return result.user as User;
    } catch (e) { setError(e instanceof Error ? e.message : 'No se pudo actualizar el usuario'); throw e; }
    finally { setIsLoading(false); }
  };

  const deleteUser = async (userId: string): Promise<boolean> => {
    setIsLoading(true); setError(null);
    try { await apiRequest(`/api/users/${encodeURIComponent(userId)}`, { method: 'DELETE' }); await refreshUsers(); await refreshAudit(); return true; }
    catch (e) { setError(e instanceof Error ? e.message : 'No se pudo desactivar el usuario'); throw e; }
    finally { setIsLoading(false); }
  };

  const toggleUserStatus = async (userId: string): Promise<User> => {
    const user = users.find(u => u.id === userId); if (!user) throw new Error('Usuario no encontrado');
    return updateUser(userId, { isActive: !user.isActive });
  };

  const hasPermissionCheck = (permission: string): boolean => {
    if (!currentUser) return false;
    return hasPermission(currentUser.role, permission);
  };

  const canAccess = (resource: string): boolean => {
    if (!currentUser) return false;
    
    // Mapeo de recursos a permisos
    const resourcePermissions: { [key: string]: string } = {
      'dashboard': 'dashboard.view',
      'analytics': 'dashboard.analytics',
      'map': 'dashboard.map',
      'users': 'users.view',
      'settings': 'system.settings',
      'audit': 'system.audit'
    };

    const requiredPermission = resourcePermissions[resource];
    return requiredPermission ? hasPermissionCheck(requiredPermission) : false;
  };

  const logAction = (action: string, resource: string, details: string, success: boolean = true) => {
    // El servidor toma la identidad y la IP desde la sesión autenticada; el navegador no puede suplantarlas.
    void apiRequest('/api/audit', { method: 'POST', body: JSON.stringify({ action, resource, details, success }) }).then(refreshAudit).catch(() => undefined);
  };

  const getAuditLogs = (filters?: { userId?: string; dateFrom?: string; dateTo?: string }): AuditLog[] => {
    let filteredLogs = [...auditLogs];

    if (filters?.userId) {
      filteredLogs = filteredLogs.filter(log => log.userId === filters.userId);
    }

    if (filters?.dateFrom) {
      filteredLogs = filteredLogs.filter(log => new Date(log.timestamp) >= new Date(filters.dateFrom!));
    }

    if (filters?.dateTo) {
      filteredLogs = filteredLogs.filter(log => new Date(log.timestamp) <= new Date(filters.dateTo!));
    }

    return filteredLogs;
  };

  const value: UserContextType = {
    currentUser,
    userSession,
    users,
    auditLogs,
    login,
    logout,
    createUser,
    updateUser,
    deleteUser,
    toggleUserStatus,
    hasPermission: hasPermissionCheck,
    canAccess,
    logAction,
    getAuditLogs,
    isLoading,
    error
  };

  return (
    <UserContext.Provider value={value}>
      {children}
    </UserContext.Provider>
  );
};

export const useUser = (): UserContextType => {
  const context = useContext(UserContext);
  if (!context) {
    throw new Error('useUser debe ser usado dentro de un UserProvider');
  }
  return context;
};
