import { useState } from 'react';
import { FaMapMarkerAlt, FaUsers, FaClock } from 'react-icons/fa';

const LocationFeed = () => {
  const [activeFilter, setActiveFilter] = useState('all');

  const events = [
    {
      id: 1,
      type: 'community_hunt',
      title: 'Caza Comunitaria de Pikachu',
      location: 'Parque Central',
      participants: 24,
      maxParticipants: 50,
      startTime: new Date(Date.now() + 2 * 60 * 60 * 1000), // En 2 horas
      endTime: new Date(Date.now() + 5 * 60 * 60 * 1000), // En 5 horas
      organizer: 'AshKetchum',
      rarity: 'common'
    },
    {
      id: 2,
      type: 'rare_sighting',
      title: 'Mewtwo Avistado',
      location: 'Torre Pokémon',
      participants: 156,
      maxParticipants: null,
      startTime: new Date(Date.now() - 30 * 60 * 1000), // Hace 30 minutos
      endTime: null,
      organizer: 'MistyWater',
      rarity: 'legendary'
    },
    {
      id: 3,
      type: 'trading_meetup',
      title: 'Encuentro de Intercambios',
      location: 'Centro Pokémon',
      participants: 42,
      maxParticipants: 100,
      startTime: new Date(Date.now() + 24 * 60 * 60 * 1000), // En 24 horas
      endTime: new Date(Date.now() + 26 * 60 * 60 * 1000), // En 26 horas
      organizer: 'BrockRock',
      rarity: 'common'
    }
  ];

  const getEventTypeColor = (type) => {
    switch (type) {
      case 'community_hunt': return 'bg-green-100 text-green-800';
      case 'rare_sighting': return 'bg-purple-100 text-purple-800';
      case 'trading_meetup': return 'bg-blue-100 text-blue-800';
      default: return 'bg-gray-100 text-gray-800';
    }
  };

  const getEventTypeText = (type) => {
    switch (type) {
      case 'community_hunt': return 'Caza Comunitaria';
      case 'rare_sighting': return 'Avistamiento Raro';
      case 'trading_meetup': return 'Encuentro Trading';
      default: return type;
    }
  };

  const getTimeStatus = (startTime, endTime) => {
    const now = new Date();
    if (endTime && now > endTime) return 'ended';
    if (now > startTime) return 'active';
    return 'upcoming';
  };

  const formatTime = (date) => {
    return date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
  };

  const filteredEvents = events.filter(event => {
    if (activeFilter === 'all') return true;
    return event.type === activeFilter;
  });

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="card">
        <h1 className="text-2xl font-bold text-gray-900">Actividad por Ubicación</h1>
        <p className="text-gray-600">Eventos y avistamientos en tiempo real</p>
      </div>

      {/* Filtros */}
      <div className="card">
        <div className="flex space-x-4 overflow-x-auto pb-2">
          {[
            { id: 'all', name: 'Todos', count: events.length },
            { id: 'community_hunt', name: 'Cazas', count: events.filter(e => e.type === 'community_hunt').length },
            { id: 'rare_sighting', name: 'Avistamientos', count: events.filter(e => e.type === 'rare_sighting').length },
            { id: 'trading_meetup', name: 'Encuentros', count: events.filter(e => e.type === 'trading_meetup').length },
          ].map((filter) => (
            <button
              key={filter.id}
              onClick={() => setActiveFilter(filter.id)}
              className={`flex-shrink-0 px-4 py-2 rounded-lg font-medium whitespace-nowrap ${
                activeFilter === filter.id
                  ? 'bg-pokemon-red text-white'
                  : 'bg-gray-100 text-gray-700 hover:bg-gray-200'
              }`}
            >
              {filter.name}
              <span className="ml-2 bg-white bg-opacity-20 px-2 py-0.5 rounded-full text-xs">
                {filter.count}
              </span>
            </button>
          ))}
        </div>
      </div>

      {/* Lista de Eventos */}
      <div className="space-y-4">
        {filteredEvents.map((event) => {
          const timeStatus = getTimeStatus(event.startTime, event.endTime);
          
          return (
            <div key={event.id} className="card hover:shadow-md transition-shadow">
              {/* Header del Evento */}
              <div className="flex items-start justify-between mb-3">
                <div className="flex items-center space-x-3">
                  <span className={`px-2 py-1 text-xs font-medium rounded-full ${getEventTypeColor(event.type)}`}>
                    {getEventTypeText(event.type)}
                  </span>
                  {timeStatus === 'active' && (
                    <span className="px-2 py-1 text-xs font-medium rounded-full bg-red-100 text-red-800">
                      En Curso
                    </span>
                  )}
                  {timeStatus === 'upcoming' && (
                    <span className="px-2 py-1 text-xs font-medium rounded-full bg-blue-100 text-blue-800">
                      Próximo
                    </span>
                  )}
                </div>
                <span className="text-xs text-gray-500">
                  por {event.organizer}
                </span>
              </div>

              {/* Contenido del Evento */}
              <h3 className="font-semibold text-lg text-gray-900 mb-2">
                {event.title}
              </h3>

              {/* Información de Ubicación y Tiempo */}
              <div className="flex items-center space-x-4 text-sm text-gray-600 mb-3">
                <div className="flex items-center space-x-1">
                  <FaMapMarkerAlt className="h-4 w-4" />
                  <span>{event.location}</span>
                </div>
                <div className="flex items-center space-x-1">
                  <FaClock className="h-4 w-4" />
                  <span>
                    {timeStatus === 'active' 
                      ? `Activo hasta ${formatTime(event.endTime)}`
                      : timeStatus === 'upcoming'
                      ? `Empieza a las ${formatTime(event.startTime)}`
                      : 'Finalizado'
                    }
                  </span>
                </div>
                <div className="flex items-center space-x-1">
                  <FaUsers className="h-4 w-4" />
                  <span>
                    {event.participants}
                    {event.maxParticipants && ` / ${event.maxParticipants}`} participantes
                  </span>
                </div>
              </div>

              {/* Barra de Progreso (para eventos con límite) */}
              {event.maxParticipants && (
                <div className="mb-3">
                  <div className="w-full bg-gray-200 rounded-full h-2">
                    <div
                      className="bg-pokemon-green h-2 rounded-full"
                      style={{ width: `${(event.participants / event.maxParticipants) * 100}%` }}
                    ></div>
                  </div>
                  <div className="text-xs text-gray-500 mt-1">
                    {event.maxParticipants - event.participants} cupos disponibles
                  </div>
                </div>
              )}

              {/* Acciones */}
              <div className="flex space-x-2">
                {timeStatus === 'upcoming' && event.maxParticipants && event.participants < event.maxParticipants && (
                  <button className="btn-primary flex-1">
                    Unirse al Evento
                  </button>
                )}
                {timeStatus === 'active' && (
                  <button className="btn-primary flex-1">
                    Participar Ahora
                  </button>
                )}
                {timeStatus === 'ended' && (
                  <button className="btn-primary flex-1" disabled>
                    Evento Finalizado
                  </button>
                )}
                <button className="flex-1 bg-gray-500 hover:bg-gray-600 text-white py-2 px-4 rounded-lg transition-colors">
                  Ver en Mapa
                </button>
              </div>
            </div>
          );
        })}
      </div>

      {/* Estado Vacío */}
      {filteredEvents.length === 0 && (
        <div className="text-center py-12">
          <div className="text-gray-400 text-6xl mb-4">🔍</div>
          <h3 className="text-lg font-medium text-gray-900 mb-2">
            No hay eventos activos
          </h3>
          <p className="text-gray-500">
            No hay eventos {activeFilter !== 'all' ? `de tipo ${activeFilter}` : ''} en este momento.
          </p>
        </div>
      )}
    </div>
  );
};

export default LocationFeed;