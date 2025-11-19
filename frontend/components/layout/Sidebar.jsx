import { FaTrophy, FaUsers, FaCompass, FaCog } from 'react-icons/fa';

const Sidebar = ({ user }) => {
  const stats = [
    { label: 'Pokémon', value: user?.pokemonCount || 0 },
    { label: 'Intercambios', value: user?.tradesCount || 0 },
    { label: 'Amigos', value: user?.friendsCount || 0 },
    { label: 'Reputación', value: user?.reputation || 0 },
  ];

  const quickActions = [
    { icon: FaUsers, label: 'Encontrar Amigos', href: '/social/friends' },
    { icon: FaCompass, label: 'Explorar Mapa', href: '/geo/map' },
    { icon: FaTrophy, label: 'Logros', href: '/profile' },
    { icon: FaCog, label: 'Configuración', href: '/profile/settings' },
  ];

  return (
    <aside className="w-full bg-white rounded-xl shadow-sm p-6 space-y-6">
      {/* Perfil Resumen */}
      <div className="text-center">
        <div className="mx-auto h-20 w-20 bg-pokemon-blue rounded-full flex items-center justify-center mb-3">
          <span className="text-2xl font-bold text-white">
            {user?.username?.charAt(0) || 'E'}
          </span>
        </div>
        <h3 className="text-lg font-semibold text-gray-900">{user?.username || 'Entrenador'}</h3>
        <p className="text-sm text-gray-500">Nivel {user?.level || 1}</p>
      </div>

      {/* Estadísticas */}
      <div className="grid grid-cols-2 gap-3">
        {stats.map((stat, index) => (
          <div key={index} className="text-center p-3 bg-gray-50 rounded-lg">
            <div className="text-lg font-bold text-pokemon-red">{stat.value}</div>
            <div className="text-xs text-gray-500">{stat.label}</div>
          </div>
        ))}
      </div>

      {/* Acciones Rápidas */}
      <div className="space-y-2">
        <h4 className="font-medium text-gray-900">Acciones Rápidas</h4>
        {quickActions.map((action, index) => {
          const Icon = action.icon;
          return (
            <a
              key={index}
              href={action.href}
              className="flex items-center space-x-3 p-2 text-sm text-gray-600 hover:text-pokemon-blue hover:bg-blue-50 rounded-lg transition-colors"
            >
              <Icon className="h-4 w-4" />
              <span>{action.label}</span>
            </a>
          );
        })}
      </div>

      {/* Eventos Próximos */}
      <div className="bg-yellow-50 border border-yellow-200 rounded-lg p-4">
        <h4 className="font-medium text-yellow-800 mb-2">Evento Activo</h4>
        <p className="text-sm text-yellow-700">
          Caza comunitaria de Pikachu - Parque Central
        </p>
        <button className="mt-2 text-xs bg-yellow-500 text-white px-2 py-1 rounded">
          Unirse
        </button>
      </div>
    </aside>
  );
};

export default Sidebar;