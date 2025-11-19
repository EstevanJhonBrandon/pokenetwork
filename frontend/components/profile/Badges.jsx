import { FaTrophy, FaStar, FaAward, FaMedal } from 'react-icons/fa';

const Badges = ({ user }) => {
  const badges = [
    {
      id: 1,
      name: 'Entrenador Novato',
      description: 'Completa el registro en PokéNetwork',
      icon: FaAward,
      color: 'gray',
      earned: true,
      earnedDate: '2024-01-10',
      rarity: 'common'
    },
    {
      id: 2,
      name: 'Intercambiador',
      description: 'Completa 10 intercambios exitosos',
      icon: FaMedal,
      color: 'blue',
      earned: true,
      earnedDate: '2024-01-15',
      rarity: 'uncommon'
    },
    {
      id: 3,
      name: 'Explorador',
      description: 'Reporta 50 avistamientos',
      icon: FaStar,
      color: 'green',
      earned: false,
      progress: 65,
      rarity: 'rare'
    },
    {
      id: 4,
      name: 'Coleccionista Élite',
      description: 'Captura 150 Pokémon diferentes',
      icon: FaTrophy,
      color: 'yellow',
      earned: false,
      progress: 42,
      rarity: 'legendary'
    },
    {
      id: 5,
      name: 'Social Pokémon',
      description: 'Agrega 25 amigos',
      icon: FaAward,
      color: 'purple',
      earned: true,
      earnedDate: '2024-01-20',
      rarity: 'uncommon'
    },
    {
      id: 6,
      name: 'Leyenda Viviente',
      description: 'Completa todos los logros',
      icon: FaTrophy,
      color: 'red',
      earned: false,
      progress: 33,
      rarity: 'mythical'
    }
  ];

  const getRarityColor = (rarity) => {
    switch (rarity) {
      case 'common': return 'border-gray-300 bg-gray-50';
      case 'uncommon': return 'border-blue-300 bg-blue-50';
      case 'rare': return 'border-green-300 bg-green-50';
      case 'legendary': return 'border-yellow-300 bg-yellow-50';
      case 'mythical': return 'border-red-300 bg-red-50';
      default: return 'border-gray-300 bg-gray-50';
    }
  };

  const getRarityText = (rarity) => {
    switch (rarity) {
      case 'common': return 'Común';
      case 'uncommon': return 'Poco Común';
      case 'rare': return 'Raro';
      case 'legendary': return 'Legendario';
      case 'mythical': return 'Mítico';
      default: return rarity;
    }
  };

  const earnedBadges = badges.filter(badge => badge.earned);
  const inProgressBadges = badges.filter(badge => !badge.earned);

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="card">
        <div className="flex items-center justify-between">
          <div>
            <h1 className="text-2xl font-bold text-gray-900">Medallas y Logros</h1>
            <p className="text-gray-600">
              {earnedBadges.length} de {badges.length} medallas obtenidas
            </p>
          </div>
          <div className="text-right">
            <div className="text-2xl font-bold text-pokemon-red">
              {(earnedBadges.length / badges.length * 100).toFixed(0)}%
            </div>
            <div className="text-sm text-gray-500">Completado</div>
          </div>
        </div>
      </div>

      {/* Progreso General */}
      <div className="card">
        <div className="w-full bg-gray-200 rounded-full h-4">
          <div
            className="bg-pokemon-red h-4 rounded-full transition-all duration-1000"
            style={{ width: `${(earnedBadges.length / badges.length) * 100}%` }}
          ></div>
        </div>
      </div>

      {/* Medallas Obtenidas */}
      <div className="card">
        <h2 className="text-xl font-semibold mb-4">Medallas Obtenidas</h2>
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
          {earnedBadges.map((badge) => {
            const Icon = badge.icon;
            return (
              <div
                key={badge.id}
                className={`p-4 border-2 rounded-lg ${getRarityColor(badge.rarity)} text-center transition-transform hover:scale-105`}
              >
                <Icon className={`h-12 w-12 mx-auto mb-3 text-pokemon-${badge.color}`} />
                <h3 className="font-semibold text-gray-900 mb-1">{badge.name}</h3>
                <p className="text-sm text-gray-600 mb-2">{badge.description}</p>
                <div className="flex items-center justify-center space-x-2 text-xs text-gray-500">
                  <span className="capitalize">{getRarityText(badge.rarity)}</span>
                  <span>•</span>
                  <span>Obtenida {new Date(badge.earnedDate).toLocaleDateString()}</span>
                </div>
              </div>
            );
          })}
        </div>
      </div>

      {/* Medallas en Progreso */}
      <div className="card">
        <h2 className="text-xl font-semibold mb-4">En Progreso</h2>
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
          {inProgressBadges.map((badge) => {
            const Icon = badge.icon;
            return (
              <div
                key={badge.id}
                className="p-4 border border-gray-200 rounded-lg bg-white text-center opacity-70"
              >
                <Icon className="h-12 w-12 mx-auto mb-3 text-gray-400" />
                <h3 className="font-semibold text-gray-900 mb-1">{badge.name}</h3>
                <p className="text-sm text-gray-600 mb-3">{badge.description}</p>
                
                {/* Barra de Progreso */}
                <div className="w-full bg-gray-200 rounded-full h-2 mb-2">
                  <div
                    className="bg-pokemon-blue h-2 rounded-full transition-all duration-500"
                    style={{ width: `${badge.progress}%` }}
                  ></div>
                </div>
                
                <div className="flex items-center justify-between text-xs text-gray-500">
                  <span className="capitalize">{getRarityText(badge.rarity)}</span>
                  <span>{badge.progress}%</span>
                </div>
              </div>
            );
          })}
        </div>
      </div>

      {/* Estadísticas de Medallas */}
      <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
        <div className="card text-center">
          <div className="text-2xl font-bold text-pokemon-red">{earnedBadges.length}</div>
          <div className="text-sm text-gray-500">Obtenidas</div>
        </div>
        <div className="card text-center">
          <div className="text-2xl font-bold text-pokemon-blue">{inProgressBadges.length}</div>
          <div className="text-sm text-gray-500">En Progreso</div>
        </div>
        <div className="card text-center">
          <div className="text-2xl font-bold text-pokemon-green">
            {badges.filter(b => b.rarity === 'legendary' || b.rarity === 'mythical').length}
          </div>
          <div className="text-sm text-gray-500">Legendarias</div>
        </div>
        <div className="card text-center">
          <div className="text-2xl font-bold text-pokemon-purple">
            {badges.filter(b => b.earned && (b.rarity === 'legendary' || b.rarity === 'mythical')).length}
          </div>
          <div className="text-sm text-gray-500">Legendarias Obtenidas</div>
        </div>
      </div>
    </div>
  );
};

export default Badges;