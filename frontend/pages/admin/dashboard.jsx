import { useState, useEffect } from 'react';
import { FaUsers, FaExchangeAlt, FaMapMarkerAlt, FaChartLine } from 'react-icons/fa';

const AdminDashboard = () => {
  const [stats, setStats] = useState({
    totalUsers: 0,
    activeUsers: 0,
    totalTrades: 0,
    totalSightings: 0,
    newUsersToday: 0,
    tradesToday: 0
  });

  const [recentActivity, setRecentActivity] = useState([]);

  useEffect(() => {
    // Simular carga de datos
    setStats({
      totalUsers: 10247,
      activeUsers: 3241,
      totalTrades: 85642,
      totalSightings: 124578,
      newUsersToday: 127,
      tradesToday: 856
    });

    setRecentActivity([
      { type: 'user', description: 'Nuevo usuario registrado: Trainer123', time: '5 min ago' },
      { type: 'trade', description: 'Intercambio completado: Pikachu ↔ Charmander', time: '12 min ago' },
      { type: 'sighting', description: 'Avistamiento reportado: Mewtwo en Torre Pokémon', time: '25 min ago' },
      { type: 'moderation', description: 'Publicación reportada fue revisada', time: '1 hora ago' },
    ]);
  }, []);

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="card">
        <h1 className="text-2xl font-bold text-gray-900">Panel de Administración</h1>
        <p className="text-gray-600">
          Resumen y estadísticas de la plataforma
        </p>
      </div>

      {/* Estadísticas Principales */}
      <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-6 gap-4">
        <div className="card text-center">
          <FaUsers className="h-8 w-8 text-pokemon-blue mx-auto mb-2" />
          <div className="text-2xl font-bold text-gray-900">{stats.totalUsers.toLocaleString()}</div>
          <div className="text-sm text-gray-500">Usuarios Totales</div>
        </div>
        
        <div className="card text-center">
          <FaChartLine className="h-8 w-8 text-pokemon-green mx-auto mb-2" />
          <div className="text-2xl font-bold text-gray-900">{stats.activeUsers.toLocaleString()}</div>
          <div className="text-sm text-gray-500">Activos Hoy</div>
        </div>
        
        <div className="card text-center">
          <FaExchangeAlt className="h-8 w-8 text-pokemon-red mx-auto mb-2" />
          <div className="text-2xl font-bold text-gray-900">{stats.totalTrades.toLocaleString()}</div>
          <div className="text-sm text-gray-500">Intercambios</div>
        </div>
        
        <div className="card text-center">
          <FaMapMarkerAlt className="h-8 w-8 text-pokemon-purple mx-auto mb-2" />
          <div className="text-2xl font-bold text-gray-900">{stats.totalSightings.toLocaleString()}</div>
          <div className="text-sm text-gray-500">Avistamientos</div>
        </div>
        
        <div className="card text-center">
          <div className="text-2xl font-bold text-gray-900">+{stats.newUsersToday}</div>
          <div className="text-sm text-gray-500">Nuevos Hoy</div>
        </div>
        
        <div className="card text-center">
          <div className="text-2xl font-bold text-gray-900">{stats.tradesToday}</div>
          <div className="text-sm text-gray-500">Intercambios Hoy</div>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Actividad Reciente */}
        <div className="card">
          <h3 className="text-lg font-semibold mb-4">Actividad Reciente</h3>
          <div className="space-y-3">
            {recentActivity.map((activity, index) => (
              <div key={index} className="flex items-center space-x-3 p-3 border border-gray-200 rounded-lg">
                <div className={`h-8 w-8 rounded-full flex items-center justify-center ${
                  activity.type === 'user' ? 'bg-blue-100' :
                  activity.type === 'trade' ? 'bg-green-100' :
                  activity.type === 'sighting' ? 'bg-purple-100' :
                  'bg-yellow-100'
                }`}>
                  {activity.type === 'user' && <FaUsers className="h-4 w-4 text-blue-600" />}
                  {activity.type === 'trade' && <FaExchangeAlt className="h-4 w-4 text-green-600" />}
                  {activity.type === 'sighting' && <FaMapMarkerAlt className="h-4 w-4 text-purple-600" />}
                  {activity.type === 'moderation' && <FaChartLine className="h-4 w-4 text-yellow-600" />}
                </div>
                <div className="flex-1">
                  <p className="text-sm text-gray-700">{activity.description}</p>
                  <p className="text-xs text-gray-500">{activity.time}</p>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Acciones Rápidas */}
        <div className="card">
          <h3 className="text-lg font-semibold mb-4">Acciones Rápidas</h3>
          <div className="space-y-3">
            <button className="w-full text-left p-4 border border-gray-200 rounded-lg hover:bg-gray-50 transition-colors">
              <h4 className="font-medium text-gray-900">Moderar Contenido</h4>
              <p className="text-sm text-gray-600">Revisar publicaciones reportadas</p>
            </button>
            
            <button className="w-full text-left p-4 border border-gray-200 rounded-lg hover:bg-gray-50 transition-colors">
              <h4 className="font-medium text-gray-900">Gestionar Usuarios</h4>
              <p className="text-sm text-gray-600">Ver y administrar usuarios</p>
            </button>
            
            <button className="w-full text-left p-4 border border-gray-200 rounded-lg hover:bg-gray-50 transition-colors">
              <h4 className="font-medium text-gray-900">Estadísticas Detalladas</h4>
              <p className="text-sm text-gray-600">Ver reportes completos</p>
            </button>
            
            <button className="w-full text-left p-4 border border-gray-200 rounded-lg hover:bg-gray-50 transition-colors">
              <h4 className="font-medium text-gray-900">Configuración del Sistema</h4>
              <p className="text-sm text-gray-600">Ajustes de la plataforma</p>
            </button>
          </div>
        </div>
      </div>

      {/* Gráficos (Placeholder) */}
      <div className="card">
        <h3 className="text-lg font-semibold mb-4">Métricas de la Plataforma</h3>
        <div className="h-64 bg-gray-200 rounded-lg flex items-center justify-center">
          <div className="text-center text-gray-500">
            <div className="text-4xl mb-2">📊</div>
            <p>Gráficos y métricas detalladas</p>
            <p className="text-sm mt-2">(En implementación real mostraría gráficos de actividad)</p>
          </div>
        </div>
      </div>
    </div>
  );
};

export default AdminDashboard;