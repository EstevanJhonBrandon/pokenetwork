import { FaUserPlus, FaMapMarkerAlt, FaExchangeAlt } from 'react-icons/fa';

const FriendList = ({ friends, onAddFriend }) => {
  const suggestedFriends = [
    { id: 1, username: 'AshKetchum', level: 25, pokemonCount: 85, online: true },
    { id: 2, username: 'MistyWater', level: 22, pokemonCount: 67, online: false },
    { id: 3, username: 'BrockRock', level: 24, pokemonCount: 72, online: true },
  ];

  return (
    <div className="space-y-6">
      {/* Buscar Amigos */}
      <div className="card">
        <h3 className="text-lg font-semibold mb-4">Buscar Entrenadores</h3>
        <div className="flex space-x-2">
          <input
            type="text"
            placeholder="Nombre de entrenador..."
            className="input-field flex-1"
          />
          <button className="btn-primary">
            <FaUserPlus className="h-4 w-4" />
          </button>
        </div>
      </div>

      {/* Amigos Conectados */}
      <div className="card">
        <h3 className="text-lg font-semibold mb-4">Amigos Conectados ({friends.filter(f => f.online).length})</h3>
        <div className="space-y-3">
          {friends.filter(f => f.online).map((friend) => (
            <div key={friend.id} className="flex items-center justify-between p-3 bg-green-50 rounded-lg">
              <div className="flex items-center space-x-3">
                <div className="relative">
                  <div className="h-10 w-10 bg-pokemon-blue rounded-full flex items-center justify-center">
                    <span className="text-white font-medium">
                      {friend.username.charAt(0)}
                    </span>
                  </div>
                  <div className="absolute -bottom-1 -right-1 h-3 w-3 bg-green-500 rounded-full border-2 border-white"></div>
                </div>
                <div>
                  <h4 className="font-medium text-gray-900">{friend.username}</h4>
                  <p className="text-xs text-gray-500">Nivel {friend.level}</p>
                </div>
              </div>
              <div className="flex space-x-2">
                <button className="p-2 text-gray-400 hover:text-pokemon-blue hover:bg-blue-50 rounded-lg">
                  <FaMapMarkerAlt className="h-4 w-4" />
                </button>
                <button className="p-2 text-gray-400 hover:text-pokemon-green hover:bg-green-50 rounded-lg">
                  <FaExchangeAlt className="h-4 w-4" />
                </button>
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* Sugerencias de Amigos */}
      <div className="card">
        <h3 className="text-lg font-semibold mb-4">Sugerencias</h3>
        <div className="space-y-3">
          {suggestedFriends.map((friend) => (
            <div key={friend.id} className="flex items-center justify-between p-3 border border-gray-200 rounded-lg">
              <div className="flex items-center space-x-3">
                <div className="h-10 w-10 bg-pokemon-purple rounded-full flex items-center justify-center">
                  <span className="text-white font-medium">
                    {friend.username.charAt(0)}
                  </span>
                </div>
                <div>
                  <h4 className="font-medium text-gray-900">{friend.username}</h4>
                  <p className="text-xs text-gray-500">
                    {friend.pokemonCount} Pokémon • Nivel {friend.level}
                  </p>
                </div>
              </div>
              <button 
                onClick={() => onAddFriend(friend.id)}
                className="btn-secondary text-sm px-3 py-1"
              >
                Agregar
              </button>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
};

export default FriendList;