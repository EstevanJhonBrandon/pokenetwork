// pages/geo/events.jsx
import { useEffect, useState } from 'react';
import EventCard from '../../components/geo/EventCard';
import { FaCalendar, FaSearch } from 'react-icons/fa';
import { geoAPI } from '../../utils/api';
import { getCurrentUser } from '../../utils/auth';
import { useRouter } from 'next/router';

const EventsPage = () => {
  const router = useRouter();

  const [events, setEvents] = useState([]);
  const [filters, setFilters] = useState({
    type: 'all',
    status: 'all'
  });

  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    loadEvents();
  }, [filters]);

  const loadEvents = async () => {
    try {
      setLoading(true);
      const res = await geoAPI.getEvents({
        type: filters.type,
        active: filters.status
      });

      // Backend devuelve { success, data: [] }
      const list = res.data.data.map(mapEventDTO);
      setEvents(list);
    } catch (err) {
      console.error(err);
      setError('No se pudieron cargar los eventos');
    } finally {
      setLoading(false);
    }
  };

  const mapEventDTO = (ev) => ({
    id: ev._id,
    type: ev.type,
    title: ev.title,
    location: ev.location_name,
    participants: ev.participants.length,
    maxParticipants: ev.max_participants,
    startTime: new Date(ev.start_time),
    endTime: ev.end_time ? new Date(ev.end_time) : null,
    organizer: ev.organizer_id?.username || 'Anónimo',
    rarity: ev.rarity,
  });

  const handleJoinEvent = async (eventId) => {
    const user = getCurrentUser();
    if (!user) return alert('Debes iniciar sesión');

    await geoAPI.joinEvent(eventId, user.id);
    await loadEvents();
  };

  const handleViewMap = (eventId) => {
    router.push(`/geo/map?event=${eventId}`);
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="card">
        <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between">
          <div>
            <h1 className="text-2xl font-bold">Eventos Pokémon</h1>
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

      {/* Filtros */}
      <div className="card">
        <div className="flex flex-col sm:flex-row gap-3">
          {/* Buscar */}
          <div className="flex-1 relative">
            <input
              className="input-field pl-8"
              placeholder="Buscar eventos..."
            />
            <FaSearch className="absolute left-2 top-3 text-gray-400" />
          </div>

          {/* Tipo */}
          <select
            value={filters.type}
            onChange={(e) =>
              setFilters({ ...filters, type: e.target.value })
            }
            className="input-field"
          >
            <option value="all">Todos</option>
            <option value="community_hunt">Cazas</option>
            <option value="rare_sighting">Avistamientos</option>
            <option value="trading_meetup">Intercambios</option>
          </select>

          {/* Estado */}
          <select
            value={filters.status}
            onChange={(e) =>
              setFilters({ ...filters, status: e.target.value })
            }
            className="input-field"
          >
            <option value="all">Todos</option>
            <option value="upcoming">Próximos</option>
            <option value="active">Activos</option>
            <option value="ended">Finalizados</option>
          </select>
        </div>
      </div>

      {/* Loading / Error */}
      {loading && (
        <div className="card text-center py-6">Cargando eventos...</div>
      )}
      {error && (
        <div className="card text-red-600">{error}</div>
      )}

      {/* Eventos */}
      {!loading && !error && (
        <>
          <div className="grid md:grid-cols-2 lg:grid-cols-3 gap-6">
            {events.map((ev) => (
              <EventCard
                key={ev.id}
                event={ev}
                onJoin={handleJoinEvent}
                onViewMap={handleViewMap}
              />
            ))}
          </div>

          {/* Empty state */}
          {events.length === 0 && (
            <div className="card text-center py-8">
              <h3>No hay eventos</h3>
              <p className="text-gray-600">
                Sé el primero en crear un evento
              </p>
            </div>
          )}
        </>
      )}
    </div>
  );
};

export default EventsPage;
