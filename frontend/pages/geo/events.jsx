import { useState } from 'react';
import EventCard from '../../components/geo/EventCard';
import { FaCalendar, FaFilter, FaSearch } from 'react-icons/fa';

const EventsPage = () => {
  const [events, setEvents] = useState([
    {
      id: 1,
      type: 'community_hunt',
      title: 'Caza Masiva de Pikachu',
      location: 'Parque Central',
      participants: 124,
      maxParticipants: 200,
      startTime: new Date(Date.now() + 2 * 60 * 60 * 1000),
      endTime: new Date(Date.now() + 5 * 60 * 60 * 1000),
      organizer: 'AshKetchum',
      rarity: 'common'
    },
    {
      id: 2,
      type: 'rare_sighting',
      title: 'Avistamiento Confirmado: Mewtwo',
      location: 'Torre Pokémon',
      participants: 856,
      maxParticipants: null,
      startTime: new Date(Date.now() - 30 * 60 * 1000),
      endTime: null,
      organizer: 'Profesor Oak',
      rarity: 'legendary'
    },
    {
      id: 3,
      type: 'trading_meetup',
      title: 'Gran Encuentro de Intercambios',
      location: 'Centro Pokémon Principal',
      participants: 89,
      maxParticipants: 150,
      startTime: new Date(Date.now() + 24 * 60 * 60 * 1000),
      endTime: new Date(Date.now() + 28 * 60 * 60 * 1000),
      organizer: 'BrockRock',
      rarity: 'common'
    }
  ]);

  const [filters, setFilters] = useState({
    type: 'all',
    status: 'all'
  });

  const handleJoinEvent = (eventId) => {
    console.log('Unirse al evento:', eventId);
    // Lógica para unirse al evento
  };

  const handleViewMap = (eventId) => {
    console.log('Ver en mapa:', eventId);
    // Lógica para mostrar en mapa
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="card">
        <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between space-y-4 sm:space-y-0">
          <div>
            <h1 className="text-2xl font-bold text-gray-900">Eventos Pokémon</h1>
            <p className="text-gray-600">
              Participa en eventos organizados por la comunidad
            </p>
          </div>
          <button className="btn-primary flex items-center space-x-2">
            <FaCalendar className="h-4 w-4" />
            <span>Crear Evento</span>
          </button>
        </div>
      </div>

      {/* Filtros y Búsqueda */}
      <div className="card">
        <div className="flex flex-col lg:flex-row lg:items-center space-y-4 lg:space-y-0 lg:space-x-4">
          <div className="flex-1 relative">
            <input
              type="text"
              placeholder="Buscar eventos..."
              className="input-field pl-10"
            />
            <FaSearch className="absolute left-3 top-3 text-gray-400" />
          </div>
          
          <div className="flex space-x-4">
            <select 
              value={filters.type}
              onChange={(e) => setFilters({...filters, type: e.target.value})}
              className="input-field lg:w-48"
            >
              <option value="all">Todos los tipos</option>
              <option value="community_hunt">Cazas</option>
              <option value="rare_sighting">Avistamientos</option>
              <option value="trading_meetup">Intercambios</option>
            </select>
            
            <select 
              value={filters.status}
              onChange={(e) => setFilters({...filters, status: e.target.value})}
              className="input-field lg:w-48"
            >
              <option value="all">Todos los estados</option>
              <option value="upcoming">Próximos</option>
              <option value="active">En curso</option>
              <option value="ended">Finalizados</option>
            </select>
          </div>
        </div>
      </div>

      {/* Lista de Eventos */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {events.map((event) => (
          <EventCard
            key={event.id}
            event={event}
            onJoin={handleJoinEvent}
            onViewMap={handleViewMap}
          />
        ))}
      </div>

      {/* Estado Vacío */}
      {events.length === 0 && (
        <div className="text-center py-12">
          <div className="text-gray-400 text-6xl mb-4">📅</div>
          <h3 className="text-lg font-medium text-gray-900 mb-2">
            No hay eventos programados
          </h3>
          <p className="text-gray-500 mb-4">
            Sé el primero en crear un evento para la comunidad.
          </p>
          <button className="btn-primary">
            Crear Primer Evento
          </button>
        </div>
      )}

      {/* Estadísticas de Eventos */}
      <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
        <div className="card text-center">
          <div className="text-2xl font-bold text-pokemon-red">
            {events.length}
          </div>
          <div className="text-sm text-gray-500">Total Eventos</div>
        </div>
        <div className="card text-center">
          <div className="text-2xl font-bold text-pokemon-blue">
            {events.filter(e => e.type === 'community_hunt').length}
          </div>
          <div className="text-sm text-gray-500">Cazas</div>
        </div>
        <div className="card text-center">
          <div className="text-2xl font-bold text-pokemon-green">
            {events.filter(e => e.type === 'rare_sighting').length}
          </div>
          <div className="text-sm text-gray-500">Avistamientos</div>
        </div>
        <div className="card text-center">
          <div className="text-2xl font-bold text-pokemon-purple">
            {events.reduce((acc, event) => acc + event.participants, 0)}
          </div>
          <div className="text-sm text-gray-500">Participantes Totales</div>
        </div>
      </div>
    </div>
  );
};

export default EventsPage;