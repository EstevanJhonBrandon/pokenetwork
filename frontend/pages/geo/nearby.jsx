import { useState, useEffect } from 'react';
import { FaMapMarkerAlt, FaUsers, FaClock } from 'react-icons/fa';

const NearbyPage = () => {
  const [nearbyData, setNearbyData] = useState({
    trainers: [],
    pokemon: [],
    events: []
  });

  const [userLocation, setUserLocation] = useState(null);

  useEffect(() => {
    // Simular obtención de datos cercanos
    const mockData = {
      trainers: [
        { id: 1, username: 'AshKetchum', distance: 0.5, level: 25, online: true },
        { id: 2, username: 'MistyWater', distance: 1.2, level: 22, online: true },
        { id: 3, username: 'BrockRock', distance: 2.8, level: 24, online: false },
      ],
      pokemon: [
        { id: 25, name: 'pikachu', distance: 0.3, rarity: 'common', reportedBy: 'AshKetchum', time: '5 min ago' },
        { id: 16, name: 'pidgey', distance: 0.8, rarity: 'common', reportedBy: 'MistyWater', time: '12 min ago' },
        { id: 129, name: 'magikarp', distance: 1.5, rarity: 'common', reportedBy: 'BrockRock', time: '25 min ago' },
        { id: 150, name: 'mewtwo', distance: 3.2, rarity: 'legendary', reportedBy: 'ProfOak', time: '1 hora ago' },
      ],
      events: [
        { id: 1, name: 'Caza de Pikachu', distance: 0.4, participants: 24, type: 'community_hunt' },
        { id: 2, name: 'Intercambio Rápido', distance: 1.1, participants: 8, type: 'trading' },
      ]
    };

    setNearbyData(mockData);

    // Simular ubicación del usuario
    setUserLocation({ lat: 40.7128, lng: -74.0060 });
  }, []);

  const getRarityColor = (rarity) => {
    switch (rarity) {
      case 'common': return 'green';
      case 'uncommon': return 'blue';
      case 'rare': return 'purple';
      case 'legendary': return 'yellow';
      default: return 'gray';
    }
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="card">
        <h1 className="text-2xl font-bold text-gray-900">Cercanía</h1>
        <p className="text-gray-600">
          Entrenadores, Pokémon y eventos cerca de ti
        </p>
        {userLocation && (
          <div className="mt-2 text-sm text-gray-500">
            📍 {userLocation.lat.toFixed(4)}, {userLocation.lng.toFixed(4)}
          </div>
        )}
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Entrenadores Cercanos */}
        <div className="card">
          <h3 className="text-lg font-semibold mb-4 flex items-center">
            <FaUsers className="h-5 w-5 text-pokemon-blue mr-2" />
            Entrenadores Cercanos ({nearbyData.trainers.length})
          </h3>
          <div className="space-y-3">
            {nearbyData.trainers.map((trainer) => (
              <div key={trainer.id} className="flex items-center justify-between p-3 border border-gray-200 rounded-lg">
                <div className="flex items-center space-x-3">
                  <div className="relative">
                    <div className="h-10 w-10 bg-pokemon-blue rounded-full flex items-center justify-center">
                      <span className="text-white font-medium">
                        {trainer.username.charAt(0)}
                      </span>
                    </div>
                    {trainer.online && (
                      <div className="absolute -bottom-1 -right-1 h-3 w-3 bg-green-500 rounded-full border-2 border-white"></div>
                    )}
                  </div>
                  <div>
                    <h4 className="font-medium text-gray-900">{trainer.username}</h4>
                    <p className="text-xs text-gray-500">Nivel {trainer.level}</p>
                  </div>
                </div>
                <div className="text-right">
                  <div className="text-sm font-medium text-gray-900">
                    {trainer.distance} km
                  </div>
                  <div className="text-xs text-gray-500">distancia</div>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Pokémon Cercanos */}
        <div className="card">
          <h3 className="text-lg font-semibold mb-4 flex items-center">
            <FaMapMarkerAlt className="h-5 w-5 text-pokemon-green mr-2" />
            Pokémon Cercanos ({nearbyData.pokemon.length})
          </h3>
          <div className="space-y-3">
            {nearbyData.pokemon.map((pokemon) => (
              <div key={pokemon.id} className="flex items-center justify-between p-3 border border-gray-200 rounded-lg">
                <div className="flex items-center space-x-3">
                  <img
                    src={`https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/${pokemon.id}.png`}
                    alt={pokemon.name}
                    className="h-10 w-10"
                  />
                  <div>
                    <h4 className="font-medium text-gray-900 capitalize">
                      {pokemon.name}
                    </h4>
                    <div className="flex items-center space-x-2 text-xs text-gray-500">
                      <span className="capitalize">{pokemon.rarity}</span>
                      <span>•</span>
                      <span>por {pokemon.reportedBy}</span>
                    </div>
                  </div>
                </div>
                <div className="text-right">
                  <div className="text-sm font-medium text-gray-900">
                    {pokemon.distance} km
                  </div>
                  <div className="text-xs text-gray-500">{pokemon.time}</div>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Eventos Cercanos */}
        <div className="card">
          <h3 className="text-lg font-semibold mb-4 flex items-center">
            <FaClock className="h-5 w-5 text-pokemon-purple mr-2" />
            Eventos Cercanos ({nearbyData.events.length})
          </h3>
          <div className="space-y-3">
            {nearbyData.events.map((event) => (
              <div key={event.id} className="p-3 border border-gray-200 rounded-lg">
                <h4 className="font-medium text-gray-900 mb-1">{event.name}</h4>
                <div className="flex items-center justify-between text-sm text-gray-600">
                  <span>{event.distance} km</span>
                  <span>{event.participants} participantes</span>
                </div>
                <button className="w-full mt-2 btn-primary text-sm py-1">
                  Unirse
                </button>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Mapa de Calor (Placeholder) */}
      <div className="card">
        <h3 className="text-lg font-semibold mb-4">Mapa de Actividad</h3>
        <div className="h-64 bg-gray-200 rounded-lg flex items-center justify-center">
          <div className="text-center text-gray-500">
            <div className="text-4xl mb-2">🗺️</div>
            <p>Mapa de calor mostrando actividad Pokémon</p>
            <p className="text-sm mt-2">(En implementación real mostraría puntos de actividad)</p>
          </div>
        </div>
      </div>

      {/* Acciones Rápidas */}
      <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
        <button className="card text-center p-4 hover:shadow-md transition-shadow">
          <div className="text-2xl mb-2">🎯</div>
          <h4 className="font-semibold">Reportar Avistamiento</h4>
          <p className="text-sm text-gray-600 mt-1">Comparte lo que ves</p>
        </button>
        
        <button className="card text-center p-4 hover:shadow-md transition-shadow">
          <div className="text-2xl mb-2">👥</div>
          <h4 className="font-semibold">Crear Grupo Local</h4>
          <p className="text-sm text-gray-600 mt-1">Reúne entrenadores</p>
        </button>
        
        <button className="card text-center p-4 hover:shadow-md transition-shadow">
          <div className="text-2xl mb-2">📢</div>
          <h4 className="font-semibold">Organizar Evento</h4>
          <p className="text-sm text-gray-600 mt-1">Planifica una caza</p>
        </button>
      </div>
    </div>
  );
};

export default NearbyPage;