import { FaCheck, FaTimes, FaUser, FaClock } from 'react-icons/fa';

const TradeCard = ({ trade, onAccept, onReject }) => {
  const getStatusColor = (status) => {
    switch (status) {
      case 'completed': return 'bg-green-100 text-green-800';
      case 'pending': return 'bg-yellow-100 text-yellow-800';
      case 'rejected': return 'bg-red-100 text-red-800';
      case 'cancelled': return 'bg-gray-100 text-gray-800';
      default: return 'bg-gray-100 text-gray-800';
    }
  };

  const getStatusText = (status) => {
    switch (status) {
      case 'completed': return 'Completado';
      case 'pending': return 'Pendiente';
      case 'rejected': return 'Rechazado';
      case 'cancelled': return 'Cancelado';
      default: return status;
    }
  };

  return (
    <div className="card hover:shadow-md transition-shadow">
      {/* Header del Intercambio */}
      <div className="flex items-center justify-between mb-4">
        <div className="flex items-center space-x-2">
          <FaUser className="text-gray-400" />
          <span className="text-sm text-gray-600">
            {trade.userOffer.username} → {trade.userReceive.username}
          </span>
        </div>
        <span className={`px-2 py-1 text-xs font-medium rounded-full ${getStatusColor(trade.status)}`}>
          {getStatusText(trade.status)}
        </span>
      </div>

      {/* Pokémon en Intercambio */}
      <div className="grid grid-cols-2 gap-4 mb-4">
        {/* Pokémon Ofrecido */}
        <div className="text-center p-3 bg-blue-50 rounded-lg">
          <div className="h-16 w-16 mx-auto bg-white rounded-full p-2 mb-2 border-2 border-pokemon-blue">
            <img 
              src={`https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/${trade.pokemonOffer.id}.png`}
              alt={trade.pokemonOffer.name}
              className="h-12 w-12 mx-auto"
            />
          </div>
          <h4 className="font-medium capitalize text-sm">
            {trade.pokemonOffer.name}
          </h4>
          <p className="text-xs text-gray-500">Nvl. {trade.pokemonOffer.level}</p>
          <div className="flex justify-center space-x-1 mt-1">
            {trade.pokemonOffer.types.map((type, index) => (
              <span 
                key={index}
                className="text-xs px-1 bg-gray-200 rounded capitalize"
              >
                {type}
              </span>
            ))}
          </div>
        </div>

        {/* Flecha de Intercambio */}
        <div className="flex items-center justify-center">
          <div className="h-8 w-8 bg-pokemon-yellow rounded-full flex items-center justify-center">
            <span className="text-white font-bold">⇄</span>
          </div>
        </div>

        {/* Pokémon Solicitado */}
        <div className="text-center p-3 bg-green-50 rounded-lg">
          <div className="h-16 w-16 mx-auto bg-white rounded-full p-2 mb-2 border-2 border-pokemon-green">
            <img 
              src={`https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/${trade.pokemonReceive.id}.png`}
              alt={trade.pokemonReceive.name}
              className="h-12 w-12 mx-auto"
            />
          </div>
          <h4 className="font-medium capitalize text-sm">
            {trade.pokemonReceive.name}
          </h4>
          <p className="text-xs text-gray-500">Nvl. {trade.pokemonReceive.level}</p>
          <div className="flex justify-center space-x-1 mt-1">
            {trade.pokemonReceive.types.map((type, index) => (
              <span 
                key={index}
                className="text-xs px-1 bg-gray-200 rounded capitalize"
              >
                {type}
              </span>
            ))}
          </div>
        </div>
      </div>

      {/* Información Adicional */}
      <div className="flex items-center justify-between text-sm text-gray-500 mb-4">
        <div className="flex items-center space-x-1">
          <FaClock className="h-3 w-3" />
          <span>{new Date(trade.createdAt).toLocaleDateString()}</span>
        </div>
        {trade.completedAt && (
          <span>Completado: {new Date(trade.completedAt).toLocaleDateString()}</span>
        )}
      </div>

      {/* Acciones */}
      {trade.status === 'pending' && trade.isOwn && (
        <div className="flex space-x-2">
          <button
            onClick={() => onAccept(trade.id)}
            className="flex-1 bg-green-500 hover:bg-green-600 text-white py-2 px-4 rounded-lg flex items-center justify-center space-x-2 transition-colors"
          >
            <FaCheck className="h-4 w-4" />
            <span>Aceptar</span>
          </button>
          <button
            onClick={() => onReject(trade.id)}
            className="flex-1 bg-red-500 hover:bg-red-600 text-white py-2 px-4 rounded-lg flex items-center justify-center space-x-2 transition-colors"
          >
            <FaTimes className="h-4 w-4" />
            <span>Rechazar</span>
          </button>
        </div>
      )}

      {trade.status === 'pending' && !trade.isOwn && (
        <div className="text-center text-sm text-gray-500">
          Esperando respuesta de {trade.userReceive.username}
        </div>
      )}
    </div>
  );
};

export default TradeCard;