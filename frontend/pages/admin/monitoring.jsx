import { useState, useEffect } from 'react';
import { FaServer, FaDatabase, FaNetworkWired, FaExclamationTriangle } from 'react-icons/fa';

const MonitoringPage = () => {
  const [systemMetrics, setSystemMetrics] = useState({
    cpu: 0,
    memory: 0,
    disk: 0,
    network: 0,
    activeConnections: 0,
    responseTime: 0
  });

  const [serviceStatus, setServiceStatus] = useState({
    api: 'healthy',
    database: 'healthy',
    cache: 'healthy',
    storage: 'healthy'
  });

  const [alerts, setAlerts] = useState([]);

  useEffect(() => {
    // Simular métricas del sistema
    const interval = setInterval(() => {
      setSystemMetrics({
        cpu: Math.random() * 100,
        memory: Math.random() * 100,
        disk: Math.random() * 100,
        network: Math.random() * 100,
        activeConnections: Math.floor(Math.random() * 1000),
        responseTime: Math.random() * 500
      });
    }, 5000);

    setServiceStatus({
      api: 'healthy',
      database: 'healthy',
      cache: 'healthy',
      storage: 'healthy'
    });

    setAlerts([
      { id: 1, level: 'warning', message: 'Alto uso de CPU en servidor de API', time: '10:30 AM' },
      { id: 2, level: 'info', message: 'Backup de base de datos completado', time: '09:15 AM' },
      { id: 3, level: 'error', message: 'Error de conexión con servicio de caché', time: '08:45 AM' },
    ]);

    return () => clearInterval(interval);
  }, []);

  const getStatusColor = (status) => {
    switch (status) {
      case 'healthy': return 'bg-green-100 text-green-800';
      case 'degraded': return 'bg-yellow-100 text-yellow-800';
      case 'unhealthy': return 'bg-red-100 text-red-800';
      default: return 'bg-gray-100 text-gray-800';
    }
  };

  const getAlertColor = (level) => {
    switch (level) {
      case 'error': return 'bg-red-50 border-red-200';
      case 'warning': return 'bg-yellow-50 border-yellow-200';
      case 'info': return 'bg-blue-50 border-blue-200';
      default: return 'bg-gray-50 border-gray-200';
    }
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="card">
        <h1 className="text-2xl font-bold text-gray-900">Monitoreo del Sistema</h1>
        <p className="text-gray-600">
          Estado y métricas en tiempo real de la infraestructura
        </p>
      </div>

      {/* Estado de Servicios */}
      <div className="card">
        <h3 className="text-lg font-semibold mb-4">Estado de Servicios</h3>
        <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
          {Object.entries(serviceStatus).map(([service, status]) => (
            <div key={service} className="text-center p-4 border border-gray-200 rounded-lg">
              <div className="flex items-center justify-center space-x-2 mb-2">
                <FaServer className="h-6 w-6 text-gray-600" />
                <span className="font-medium capitalize">{service}</span>
              </div>
              <span className={`px-2 py-1 text-xs font-medium rounded-full ${getStatusColor(status)}`}>
                {status === 'healthy' ? 'Saludable' : status === 'degraded' ? 'Degradado' : 'No Saludable'}
              </span>
            </div>
          ))}
        </div>
      </div>

      {/* Métricas del Sistema */}
      <div className="card">
        <h3 className="text-lg font-semibold mb-4">Métricas del Sistema</h3>
        <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-6 gap-4">
          <div className="text-center p-4 bg-gray-50 rounded-lg">
            <FaServer className="h-8 w-8 text-pokemon-blue mx-auto mb-2" />
            <div className="text-2xl font-bold text-gray-900">
              {systemMetrics.cpu.toFixed(1)}%
            </div>
            <div className="text-sm text-gray-500">CPU</div>
          </div>
          
          <div className="text-center p-4 bg-gray-50 rounded-lg">
            <FaDatabase className="h-8 w-8 text-pokemon-green mx-auto mb-2" />
            <div className="text-2xl font-bold text-gray-900">
              {systemMetrics.memory.toFixed(1)}%
            </div>
            <div className="text-sm text-gray-500">Memoria</div>
          </div>
          
          <div className="text-center p-4 bg-gray-50 rounded-lg">
            <FaNetworkWired className="h-8 w-8 text-pokemon-red mx-auto mb-2" />
            <div className="text-2xl font-bold text-gray-900">
              {systemMetrics.disk.toFixed(1)}%
            </div>
            <div className="text-sm text-gray-500">Disco</div>
          </div>
          
          <div className="text-center p-4 bg-gray-50 rounded-lg">
            <div className="text-2xl font-bold text-gray-900">
              {systemMetrics.network.toFixed(1)}%
            </div>
            <div className="text-sm text-gray-500">Red</div>
          </div>
          
          <div className="text-center p-4 bg-gray-50 rounded-lg">
            <div className="text-2xl font-bold text-gray-900">
              {systemMetrics.activeConnections}
            </div>
            <div className="text-sm text-gray-500">Conexiones</div>
          </div>
          
          <div className="text-center p-4 bg-gray-50 rounded-lg">
            <div className="text-2xl font-bold text-gray-900">
              {systemMetrics.responseTime.toFixed(0)}ms
            </div>
            <div className="text-sm text-gray-500">Respuesta</div>
          </div>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Alertas Recientes */}
        <div className="card">
          <h3 className="text-lg font-semibold mb-4 flex items-center">
            <FaExclamationTriangle className="h-5 w-5 text-yellow-500 mr-2" />
            Alertas Recientes
          </h3>
          <div className="space-y-3">
            {alerts.map((alert) => (
              <div
                key={alert.id}
                className={`p-3 border rounded-lg ${getAlertColor(alert.level)}`}
              >
                <div className="flex items-center justify-between">
                  <span className="font-medium text-sm">{alert.message}</span>
                  <span className="text-xs text-gray-500">{alert.time}</span>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Gráficos de Rendimiento */}
        <div className="card">
          <h3 className="text-lg font-semibold mb-4">Rendimiento</h3>
          <div className="h-64 bg-gray-200 rounded-lg flex items-center justify-center">
            <div className="text-center text-gray-500">
              <div className="text-4xl mb-2">📈</div>
              <p>Gráficos de rendimiento</p>
              <p className="text-sm mt-2">(En implementación real mostraría métricas en tiempo real)</p>
            </div>
          </div>
        </div>
      </div>

      {/* Acciones de Administración */}
      <div className="card">
        <h3 className="text-lg font-semibold mb-4">Acciones del Sistema</h3>
        <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
          <button className="p-4 border border-gray-200 rounded-lg hover:bg-gray-50 transition-colors text-center">
            <div className="text-lg mb-2">🔄</div>
            <span className="text-sm font-medium">Reiniciar Servicios</span>
          </button>
          
          <button className="p-4 border border-gray-200 rounded-lg hover:bg-gray-50 transition-colors text-center">
            <div className="text-lg mb-2">💾</div>
            <span className="text-sm font-medium">Backup Now</span>
          </button>
          
          <button className="p-4 border border-gray-200 rounded-lg hover:bg-gray-50 transition-colors text-center">
            <div className="text-lg mb-2">🔍</div>
            <span className="text-sm font-medium">Ver Logs</span>
          </button>
          
          <button className="p-4 border border-gray-200 rounded-lg hover:bg-gray-50 transition-colors text-center">
            <div className="text-lg mb-2">⚙️</div>
            <span className="text-sm font-medium">Configuración</span>
          </button>
        </div>
      </div>
    </div>
  );
};

export default MonitoringPage;