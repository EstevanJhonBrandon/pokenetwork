import { useState, useEffect } from 'react';
import { FaCrosshairs, FaFilter, FaExclamationTriangle } from 'react-icons/fa';

// Nota: Para implementación real necesitarías react-leaflet
const Map = () => {
  const [userLocation, setUserLocation] = useState(null);
  const [sightings, setSightings] = useState([]);
  const [showFilters, setShowFilters] = useState(false);
  const [filters, setFilters] = useState({
    pokemonType: '',
    rarity: '',
    timeRange: '24h'
  });

  // Datos de ejemplo
  const mockSightings = [
    {
      id: 1,
      pokemon: { id: 25, name: 'pikachu', types: ['electric'] },
      location: { lat: 40.7128, lng: -74.0060 },
      reportedBy: 'AshKetchum',
      timestamp: new Date(Date.now() - 2 * 60 * 60 * 1000), // 2 horas atrás
      rarity: 'common'
    },
    {
      id: 2,
      pokemon: { id: 150, name: 'mewtwo', types: ['psychic'] },
      location: { lat: 40.7589, lng: -73.9851 },
      reportedBy: 'MistyWater',
      timestamp: new Date(Date.now() - 30 * 60 * 1000), // 30 minutos atrás
      rarity: 'legendary'
    }
  ];

  useEffect(() => {
    // Simular obtención de ubicación del usuario
    const getLocation = () => {
      if (navigator.geolocation) {
        navigator.geolocation.getCurrentPosition(
          (position) => {
            setUserLocation({
              lat: position.coords.latitude,
              lng: position.coords.longitude
            });
          },
          (error) => {
            console.error('Error obteniendo ubicación:', error);
            // Ubicación por defecto (NYC)
            setUserLocation({ lat: 40.7128, lng: -74.0060 });
          }
        );
      } else {
        setUserLocation({ lat: 40.7128, lng: -74.0060 });
      }
    };

    getLocation();
    setSightings(mockSightings);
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

  const getTimeAgo = (timestamp) => {
    const now = new Date();
    const diff = now - timestamp;
    const hours = Math.floor(diff / (1000 * 60 * 60));
    const minutes = Math.floor((diff % (1000 * 60 * 60)) / (1000 * 60));

    if (hours > 0) return `Hace ${hours}h`;
    if (minutes > 0) return `Hace ${minutes}m`;
    return 'Ahora mismo';
  };

  const centerOnUser = () => {
    if (userLocation) {
      console.log('Centrando en usuario:', userLocation);
      // En implementación real: map.setView([userLocation.lat, userLocation.lng])
    }
  };

  return (
    <div className="space-y-6">
      {/* Controles del Mapa */}
      <div className="card">
        <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between space-y-4 sm:space-y-0">
          <div>
            <h1 className="text-2xl font-bold text-gray-900">Mapa Pokémon</h1>
            <p className="text-gray-600">
              Explora avistamientos reportados por la comunidad
            </p>
          </div>
          
          <div className="flex space-x-3">
            <button
              onClick={centerOnUser}
              className="flex items-center space-x-2 px-4 py-2 bg-white border border-gray-300 rounded-lg hover:bg-gray-50"
            >
              <FaCrosshairs className="h-4 w-4" />
              <span>Mi Ubicación</span>
            </button>
            
            <button
              onClick={() => setShowFilters(!showFilters)}
              className="flex items-center space-x-2 px-4 py-2 bg-white border border-gray-300 rounded-lg hover:bg-gray-50"
            >
              <FaFilter className="h-4 w-4" />
              <span>Filtros</span>
            </button>
          </div>
        </div>

        {/* Filtros Expandidos */}
        {showFilters && (
          <div className="mt-4 p-4 bg-gray-50 rounded-lg">
            <div className="grid grid-cols-1 sm:grid-cols-4 gap-4">
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Tipo
                </label>
                <select 
                  value={filters.pokemonType}
                  onChange={(e) => setFilters({...filters, pokemonType: e.target.value})}
                  className="input-field"
                >
                  <option value="">Todos</option>
                  <option value="fire">Fuego</option>
                  <option value="water">Agua</option>
                  <option value="electric">Eléctrico</option>
                </select>
              </div>
              
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Rareza
                </label>
                <select 
                  value={filters.rarity}
                  onChange={(e) => setFilters({...filters, rarity: e.target.value})}
                  className="input-field"
                >
                  <option value="">Todas</option>
                  <option value="common">Común</option>
                  <option value="uncommon">Poco Común</option>
                  <option value="rare">Raro</option>
                  <option value="legendary">Legendario</option>
                </select>
              </div>
              
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Tiempo
                </label>
                <select 
                  value={filters.timeRange}
                  onChange={(e) => setFilters({...filters, timeRange: e.target.value})}
                  className="input-field"
                >
                  <option value="1h">Última hora</option>
                  <option value="24h">Últimas 24h</option>
                  <option value="7d">Última semana</option>
                </select>
              </div>
              
              <div className="flex items-end">
                <button
                  onClick={() => setFilters({ pokemonType: '', rarity: '', timeRange: '24h' })}
                  className="w-full bg-gray-500 hover:bg-gray-600 text-white py-2 px-4 rounded-lg transition-colors"
                >
                  Limpiar
                </button>
              </div>
            </div>
          </div>
        )}
      </div>

      {/* Mapa y Lista */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Mapa (Placeholder) */}
        <div className="lg:col-span-2">
          <div className="card h-96 lg:h-[600px]">
            <div className="w-full h-full bg-gray-200 rounded-lg flex items-center justify-center">
              <div className="text-center text-gray-500">
                <div className="text-4xl mb-4">🗺️</div>
                <p className="text-lg font-medium">Mapa Interactivo</p>
                <p className="text-sm mt-2">
                  {userLocation 
                    ? `Ubicación: ${userLocation.lat.toFixed(4)}, ${userLocation.lng.toFixed(4)}`
                    : 'Obteniendo ubicación...'
                  }
                </p>
                <p className="text-xs mt-4">
                  En una implementación real, aquí estaría un mapa de Leaflet/Google Maps
                  mostrando los avistamientos y tu ubicación actual.
                </p>
              </div>
            </div>
          </div>
        </div>

        {/* Lista de Avistamientos */}
        <div className="space-y-4">
          <div className="card">
            <h3 className="text-lg font-semibold mb-4">
              Avistamientos Cercanos ({sightings.length})
            </h3>
            
            <div className="space-y-3 max-h-96 overflow-y-auto">
              {sightings.map((sighting) => (
                <div
                  key={sighting.id}
                  className="p-3 border border-gray-200 rounded-lg hover:shadow-md transition-shadow"
                >
                  <div className="flex items-start space-x-3">
                    <img
                      src={`https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/${sighting.pokemon.id}.png`}
                      alt={sighting.pokemon.name}
                      className="h-12 w-12 flex-shrink-0"
                    />
                    
                    <div className="flex-1 min-w-0">
                      <div className="flex items-center justify-between">
                        <h4 className="font-medium capitalize text-sm">
                          {sighting.pokemon.name}
                        </h4>
                        <span className={`text-xs px-2 py-1 rounded-full bg-${getRarityColor(sighting.rarity)}-100 text-${getRarityColor(sighting.rarity)}-800`}>
                          {sighting.rarity}
                        </span>
                      </div>
                      
                      <div className="flex items-center space-x-2 mt-1">
                        <span className="text-xs text-gray-500">
                          por {sighting.reportedBy}
                        </span>
                        <span className="text-xs text-gray-400">•</span>
                        <span className="text-xs text-gray-500">
                          {getTimeAgo(sighting.timestamp)}
                        </span>
                      </div>
                      
                      <div className="flex items-center space-x-1 mt-2">
                        {sighting.pokemon.types.map((type) => (
                          <span
                            key={type}
                            className="text-xs px-2 py-1 bg-gray-200 rounded capitalize"
                          >
                            {type}
                          </span>
                        ))}
                      </div>
                    </div>
                  </div>
                  
                  <div className="flex space-x-2 mt-3">
                    <button className="flex-1 bg-pokemon-blue hover:bg-blue-600 text-white text-sm py-1 px-2 rounded transition-colors">
                      Ver en Mapa
                    </button>
                    <button className="flex-1 bg-pokemon-green hover:bg-green-600 text-white text-sm py-1 px-2 rounded transition-colors">
                      Reportar Avistamiento
                    </button>
                  </div>
                </div>
              ))}
            </div>
          </div>

          {/* Reportar Avistamiento Rápido */}
          <div className="card bg-yellow-50 border-yellow-200">
            <div className="flex items-start space-x-3">
              <FaExclamationTriangle className="h-5 w-5 text-yellow-600 mt-0.5" />
              <div>
                <h4 className="font-semibold text-yellow-800">
                  ¿Viste un Pokémon?
                </h4>
                <p className="text-sm text-yellow-700 mt-1">
                  Reporta avistamientos para ayudar a otros entrenadores.
                </p>
                <button className="mt-2 bg-yellow-500 hover:bg-yellow-600 text-white text-sm py-2 px-4 rounded-lg transition-colors">
                  Reportar Avistamiento
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default Map;