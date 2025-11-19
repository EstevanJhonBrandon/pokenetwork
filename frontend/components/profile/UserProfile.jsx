import { useState } from 'react';
import { FaEdit, FaTrophy, FaUsers, FaExchangeAlt, FaMapMarkerAlt } from 'react-icons/fa';

const UserProfile = ({ user, isOwnProfile = false }) => {
  const [isEditing, setIsEditing] = useState(false);
  const [editedUser, setEditedUser] = useState(user);

  const stats = [
    { icon: FaTrophy, label: 'Pokémon Capturados', value: user.pokemonCount, color: 'red' },
    { icon: FaExchangeAlt, label: 'Intercambios Completados', value: user.tradesCompleted, color: 'blue' },
    { icon: FaUsers, label: 'Amigos', value: user.friendsCount, color: 'green' },
    { icon: FaMapMarkerAlt, label: 'Avistamientos Reportados', value: user.sightingsReported, color: 'purple' },
  ];

  const recentActivity = [
    { type: 'trade', description: 'Intercambió Pikachu por Charmander', time: '2 horas ago' },
    { type: 'sighting', description: 'Reportó avistamiento de Mewtwo', time: '5 horas ago' },
    { type: 'friend', description: 'Agregó a MistyWater como amigo', time: '1 día ago' },
  ];

  const handleSave = () => {
    // Aquí iría la llamada a la API para guardar los cambios
    console.log('Guardando cambios:', editedUser);
    setIsEditing(false);
  };

  return (
    <div className="space-y-6">
      {/* Header del Perfil */}
      <div className="card">
        <div className="flex flex-col md:flex-row md:items-start space-y-4 md:space-y-0 md:space-x-6">
          {/* Avatar */}
          <div className="flex-shrink-0">
            <div className="h-24 w-24 bg-pokemon-blue rounded-full flex items-center justify-center">
              <span className="text-white text-2xl font-bold">
                {user.username.charAt(0)}
              </span>
            </div>
          </div>

          {/* Información del Usuario */}
          <div className="flex-1">
            <div className="flex items-start justify-between">
              <div>
                {isEditing ? (
                  <input
                    type="text"
                    value={editedUser.username}
                    onChange={(e) => setEditedUser({...editedUser, username: e.target.value})}
                    className="text-2xl font-bold bg-white border border-gray-300 rounded px-2 py-1"
                  />
                ) : (
                  <h1 className="text-2xl font-bold text-gray-900">{user.username}</h1>
                )}
                <p className="text-gray-600 mt-1">Entrenador Pokémon Nivel {user.level}</p>
                <p className="text-sm text-gray-500 mt-2">{user.bio}</p>
              </div>

              {isOwnProfile && (
                <button
                  onClick={() => isEditing ? handleSave() : setIsEditing(true)}
                  className="flex items-center space-x-2 px-4 py-2 border border-gray-300 rounded-lg hover:bg-gray-50"
                >
                  <FaEdit className="h-4 w-4" />
                  <span>{isEditing ? 'Guardar' : 'Editar'}</span>
                </button>
              )}
            </div>

            {/* Estadísticas */}
            <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mt-6">
              {stats.map((stat, index) => {
                const Icon = stat.icon;
                return (
                  <div key={index} className="text-center p-3 bg-gray-50 rounded-lg">
                    <Icon className={`h-6 w-6 mx-auto text-pokemon-${stat.color}`} />
                    <div className="text-xl font-bold text-gray-900 mt-1">{stat.value}</div>
                    <div className="text-xs text-gray-500">{stat.label}</div>
                  </div>
                );
              })}
            </div>
          </div>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Información Detallada */}
        <div className="lg:col-span-2 space-y-6">
          {/* Biografía */}
          <div className="card">
            <h3 className="text-lg font-semibold mb-4">Biografía</h3>
            {isEditing ? (
              <textarea
                value={editedUser.bio}
                onChange={(e) => setEditedUser({...editedUser, bio: e.target.value})}
                className="input-field h-24"
                placeholder="Cuéntanos sobre tu aventura Pokémon..."
              />
            ) : (
              <p className="text-gray-700">
                {user.bio || `${user.username} no ha escrito una biografía todavía.`}
              </p>
            )}
          </div>

          {/* Actividad Reciente */}
          <div className="card">
            <h3 className="text-lg font-semibold mb-4">Actividad Reciente</h3>
            <div className="space-y-3">
              {recentActivity.map((activity, index) => (
                <div key={index} className="flex items-center space-x-3 p-3 border border-gray-200 rounded-lg">
                  <div className={`h-8 w-8 rounded-full flex items-center justify-center ${
                    activity.type === 'trade' ? 'bg-blue-100' :
                    activity.type === 'sighting' ? 'bg-green-100' :
                    'bg-purple-100'
                  }`}>
                    {activity.type === 'trade' && <FaExchangeAlt className="h-4 w-4 text-blue-600" />}
                    {activity.type === 'sighting' && <FaMapMarkerAlt className="h-4 w-4 text-green-600" />}
                    {activity.type === 'friend' && <FaUsers className="h-4 w-4 text-purple-600" />}
                  </div>
                  <div className="flex-1">
                    <p className="text-sm text-gray-700">{activity.description}</p>
                    <p className="text-xs text-gray-500">{activity.time}</p>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>

        {/* Información Lateral */}
        <div className="space-y-6">
          {/* Detalles del Entrenador */}
          <div className="card">
            <h3 className="text-lg font-semibold mb-4">Detalles del Entrenador</h3>
            <div className="space-y-3">
              <div className="flex justify-between">
                <span className="text-gray-600">Registro</span>
                <span className="font-medium">{new Date(user.joinDate).toLocaleDateString()}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-600">Reputación</span>
                <span className="font-medium">{user.reputation} ★</span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-600">Equipo</span>
                <span className="font-medium capitalize">{user.team || 'No asignado'}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-600">Región</span>
                <span className="font-medium">{user.region || 'Kanto'}</span>
              </div>
            </div>
          </div>

          {/* Pokémon Favoritos */}
          <div className="card">
            <h3 className="text-lg font-semibold mb-4">Pokémon Favoritos</h3>
            <div className="grid grid-cols-3 gap-3">
              {user.favoritePokemon?.map((pokemon, index) => (
                <div key={index} className="text-center">
                  <img
                    src={`https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/${pokemon.id}.png`}
                    alt={pokemon.name}
                    className="h-12 w-12 mx-auto"
                  />
                  <span className="text-xs font-medium capitalize block mt-1">
                    {pokemon.name}
                  </span>
                </div>
              ))}
            </div>
          </div>

          {/* Acciones Rápidas */}
          {!isOwnProfile && (
            <div className="card">
              <h3 className="text-lg font-semibold mb-4">Acciones</h3>
              <div className="space-y-2">
                <button className="w-full btn-primary py-2">
                  Agregar Amigo
                </button>
                <button className="w-full bg-pokemon-green hover:bg-green-600 text-white py-2 px-4 rounded-lg transition-colors">
                  Ofrecer Intercambio
                </button>
                <button className="w-full bg-gray-500 hover:bg-gray-600 text-white py-2 px-4 rounded-lg transition-colors">
                  Enviar Mensaje
                </button>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export default UserProfile;