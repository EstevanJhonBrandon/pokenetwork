import { FaUsers, FaMapMarkerAlt, FaClock, FaStar } from 'react-icons/fa';

const EventCard = ({ event, onJoin, onViewMap }) => {
  const getTimeStatus = (startTime, endTime) => {
    const now = new Date();
    if (endTime && now > endTime) return 'ended';
    if (now > startTime) return 'active';
    return 'upcoming';
  };

  const formatDate = (date) => {
    return date.toLocaleDateString('es-ES', {
      weekday: 'short',
      month: 'short',
      day: 'numeric'
    });
  };

  const formatTime = (date) => {
    return date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
  };

  const timeStatus = getTimeStatus(event.startTime, event.endTime);

  return (
    <div className="card hover:shadow-lg transition-all duration-300">
      {/* Badge de Estado */}
      <div className="flex justify-between items-start mb-3">
        <span className={`px-2 py-1 text-xs font-medium rounded-full ${
          timeStatus === 'active' 
            ? 'bg-red-100 text-red-800' 
            : timeStatus === 'upcoming'
            ? 'bg-blue-100 text-blue-800'
            : 'bg-gray-100 text-gray-800'
        }`}>
          {timeStatus === 'active' ? 'En Curso' : 
           timeStatus === 'upcoming' ? 'Próximo' : 'Finalizado'}
        </span>
        {event.rarity === 'legendary' && (
          <FaStar className="text-yellow-500" />
        )}
      </div>

      {/* Imagen del Evento */}
      <div className="h-32 bg-gradient-to-r from-blue-400 to-purple-500 rounded-lg mb-3 flex items-center justify-center">
        <div className="text-white text-center">
          <div className="text-2xl mb-1">🎯</div>
          <h3 className="font-bold text-lg">{event.title}</h3>
        </div>
      </div>

      {/* Información del Evento */}
      <div className="space-y-2">
        <div className="flex items-center text-sm text-gray-600">
          <FaMapMarkerAlt className="h-4 w-4 mr-2" />
          <span>{event.location}</span>
        </div>

        <div className="flex items-center text-sm text-gray-600">
          <FaClock className="h-4 w-4 mr-2" />
          <span>
            {formatDate(event.startTime)} a las {formatTime(event.startTime)}
            {event.endTime && ` - ${formatTime(event.endTime)}`}
          </span>
        </div>

        <div className="flex items-center text-sm text-gray-600">
          <FaUsers className="h-4 w-4 mr-2" />
          <span>
            {event.participants}
            {event.maxParticipants && ` / ${event.maxParticipants}`} participantes
          </span>
        </div>
      </div>

      {/* Barra de Progreso */}
      {event.maxParticipants && (
        <div className="mt-3">
          <div className="w-full bg-gray-200 rounded-full h-2">
            <div
              className="bg-pokemon-green h-2 rounded-full transition-all duration-500"
              style={{ width: `${(event.participants / event.maxParticipants) * 100}%` }}
            ></div>
          </div>
          <div className="text-xs text-gray-500 mt-1 text-center">
            {event.maxParticipants - event.participants} cupos disponibles
          </div>
        </div>
      )}

      {/* Acciones */}
      <div className="mt-4 flex space-x-2">
        {timeStatus === 'upcoming' && event.maxParticipants && event.participants < event.maxParticipants && (
          <button
            onClick={() => onJoin(event.id)}
            className="flex-1 btn-primary text-sm py-2"
          >
            Unirse
          </button>
        )}
        {timeStatus === 'active' && (
          <button
            onClick={() => onJoin(event.id)}
            className="flex-1 bg-red-500 hover:bg-red-600 text-white text-sm py-2 px-3 rounded-lg transition-colors"
          >
            Participar
          </button>
        )}
        {timeStatus === 'ended' && (
          <button
            disabled
            className="flex-1 bg-gray-400 text-white text-sm py-2 px-3 rounded-lg cursor-not-allowed"
          >
            Finalizado
          </button>
        )}
        
        <button
          onClick={() => onViewMap(event.id)}
          className="flex-1 bg-gray-500 hover:bg-gray-600 text-white text-sm py-2 px-3 rounded-lg transition-colors"
        >
          Ver Mapa
        </button>
      </div>

      {/* Información del Organizador */}
      <div className="mt-3 pt-3 border-t border-gray-200">
        <div className="flex items-center justify-between text-xs text-gray-500">
          <span>Organizado por</span>
          <span className="font-medium">{event.organizer}</span>
        </div>
      </div>
    </div>
  );
};

export default EventCard;