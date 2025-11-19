import { FaChartLine, FaTrophy, FaTrendingUp, FaCalendar } from 'react-icons/fa';

const StatsDashboard = ({ user }) => {
  const weeklyStats = {
    pokemonCaught: [12, 19, 8, 15, 22, 18, 14],
    tradesCompleted: [3, 7, 2, 5, 8, 4, 6],
    friendsAdded: [2, 5, 1, 3, 7, 4, 2],
    sightingsReported: [8, 12, 6, 10, 15, 11, 9]
  };

  const achievements = [
    { id: 1, name: 'Primer Intercambio', description: 'Completa tu primer intercambio', completed: true, progress: 100 },
    { id: 2, name: 'Coleccionista Novato', description: 'Captura 50 Pokémon diferentes', completed: false, progress: 72 },
    { id: 3, name: 'Social Pokémon', description: 'Agrega 10 amigos', completed: true, progress: 100 },
    { id: 4, name: 'Explorador', description: 'Reporta 25 avistamientos', completed: false, progress: 56 },
  ];

  const getBarColor = (value, max = 25) => {
    const percentage = (value / max) * 100;
    if (percentage >= 80) return 'bg-green-500';
    if (percentage >= 60) return 'bg-blue-500';
    if (percentage >= 40) return 'bg-yellow-500';
    return 'bg-red-500';
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="card">
        <h1 className="text-2xl font-bold text-gray-900">Dashboard de Estadísticas</h1>
        <p className="text-gray-600">Sigue tu progreso como entrenador Pokémon</p>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Estadísticas Principales */}
        <div className="lg:col-span-2 space-y-6">
          {/* Tarjetas de Resumen */}
          <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
            <div className="card text-center">
              <FaTrophy className="h-8 w-8 text-pokemon-red mx-auto mb-2" />
              <div className="text-2xl font-bold text-gray-900">{user.pokemonCount}</div>
              <div className="text-sm text-gray-500">Pokémon</div>
            </div>
            <div className="card text-center">
              <FaTrendingUp className="h-8 w-8 text-pokemon-blue mx-auto mb-2" />
              <div className="text-2xl font-bold text-gray-900">{user.tradesCompleted}</div>
              <div className="text-sm text-gray-500">Intercambios</div>
            </div>
            <div className="card text-center">
              <FaChartLine className="h-8 w-8 text-pokemon-green mx-auto mb-2" />
              <div className="text-2xl font-bold text-gray-900">{user.friendsCount}</div>
              <div className="text-sm text-gray-500">Amigos</div>
            </div>
            <div className="card text-center">
              <FaCalendar className="h-8 w-8 text-pokemon-purple mx-auto mb-2" />
              <div className="text-2xl font-bold text-gray-900">{user.sightingsReported}</div>
              <div className="text-sm text-gray-500">Avistamientos</div>
            </div>
          </div>

          {/* Gráfico de Actividad Semanal */}
          <div className="card">
            <h3 className="text-lg font-semibold mb-4">Actividad de la Semana</h3>
            <div className="space-y-4">
              {Object.entries(weeklyStats).map(([key, data]) => (
                <div key={key} className="flex items-center space-x-3">
                  <div className="w-24 text-sm text-gray-600 capitalize">
                    {key.replace(/([A-Z])/g, ' $1').toLowerCase()}
                  </div>
                  <div className="flex-1 flex items-center space-x-1">
                    {data.map((value, index) => (
                      <div
                        key={index}
                        className={`flex-1 h-8 ${getBarColor(value)} rounded-t transition-all duration-500`}
                        style={{ height: `${(value / 25) * 100}%` }}
                        title={`Día ${index + 1}: ${value}`}
                      ></div>
                    ))}
                  </div>
                  <div className="w-8 text-sm font-medium text-gray-900">
                    {data.reduce((a, b) => a + b, 0)}
                  </div>
                </div>
              ))}
            </div>
            <div className="flex justify-between mt-4 text-xs text-gray-500">
              {['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'].map((day) => (
                <span key={day}>{day}</span>
              ))}
            </div>
          </div>
        </div>

        {/* Logros y Progreso */}
        <div className="space-y-6">
          {/* Progreso de Nivel */}
          <div className="card">
            <h3 className="text-lg font-semibold mb-4">Progreso de Nivel</h3>
            <div className="text-center">
              <div className="text-3xl font-bold text-pokemon-red mb-2">
                Nivel {user.level}
              </div>
              <div className="w-full bg-gray-200 rounded-full h-4 mb-2">
                <div
                  className="bg-pokemon-red h-4 rounded-full transition-all duration-1000"
                  style={{ width: `${user.levelProgress}%` }}
                ></div>
              </div>
              <div className="text-sm text-gray-600">
                {user.experience} / {user.nextLevelExp} EXP
              </div>
            </div>
          </div>

          {/* Logros */}
          <div className="card">
            <h3 className="text-lg font-semibold mb-4">Logros</h3>
            <div className="space-y-3">
              {achievements.map((achievement) => (
                <div
                  key={achievement.id}
                  className={`p-3 border rounded-lg ${
                    achievement.completed
                      ? 'border-green-200 bg-green-50'
                      : 'border-gray-200'
                  }`}
                >
                  <div className="flex items-center justify-between mb-2">
                    <h4 className="font-medium text-gray-900">{achievement.name}</h4>
                    {achievement.completed ? (
                      <span className="text-green-600 text-sm font-medium">★ Completado</span>
                    ) : (
                      <span className="text-gray-500 text-sm">{achievement.progress}%</span>
                    )}
                  </div>
                  <p className="text-sm text-gray-600 mb-2">{achievement.description}</p>
                  {!achievement.completed && (
                    <div className="w-full bg-gray-200 rounded-full h-2">
                      <div
                        className="bg-pokemon-blue h-2 rounded-full transition-all duration-500"
                        style={{ width: `${achievement.progress}%` }}
                      ></div>
                    </div>
                  )}
                </div>
              ))}
            </div>
          </div>

          {/* Comparativa con Comunidad */}
          <div className="card">
            <h3 className="text-lg font-semibold mb-4">En la Comunidad</h3>
            <div className="space-y-3 text-sm">
              <div className="flex justify-between">
                <span className="text-gray-600">Ranking Global</span>
                <span className="font-medium">#{(user.ranking || 1247).toLocaleString()}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-600">Mejor Logro</span>
                <span className="font-medium">Coleccionista Avanzado</span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-600">Días Consecutivos</span>
                <span className="font-medium">{user.streakDays || 12}</span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default StatsDashboard;