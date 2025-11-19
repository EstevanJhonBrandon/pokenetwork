import { useState } from 'react';
import FriendList from '../../components/social/FriendList';

const FriendsPage = () => {
  const [friends, setFriends] = useState([
    { id: 1, username: 'AshKetchum', level: 25, pokemonCount: 85, online: true },
    { id: 2, username: 'MistyWater', level: 22, pokemonCount: 67, online: false },
    { id: 3, username: 'BrockRock', level: 24, pokemonCount: 72, online: true },
    { id: 4, username: 'GaryOak', level: 26, pokemonCount: 92, online: false },
  ]);

  const handleAddFriend = (friendId) => {
    // Lógica para agregar amigo
    console.log('Agregar amigo:', friendId);
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="card">
        <h1 className="text-2xl font-bold text-gray-900">Amigos</h1>
        <p className="text-gray-600">
          Gestiona tu lista de amigos y conecta con otros entrenadores
        </p>
      </div>

      {/* Contenido Principal */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <div className="lg:col-span-2">
          <FriendList friends={friends} onAddFriend={handleAddFriend} />
        </div>
        
        {/* Estadísticas de Amigos */}
        <div className="space-y-6">
          <div className="card">
            <h3 className="text-lg font-semibold mb-4">Resumen de Amigos</h3>
            <div className="space-y-3">
              <div className="flex justify-between">
                <span className="text-gray-600">Total de Amigos</span>
                <span className="font-medium">{friends.length}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-600">En Línea</span>
                <span className="font-medium text-green-600">
                  {friends.filter(f => f.online).length}
                </span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-600">Nivel Promedio</span>
                <span className="font-medium">
                  {Math.round(friends.reduce((acc, f) => acc + f.level, 0) / friends.length)}
                </span>
              </div>
            </div>
          </div>

          <div className="card">
            <h3 className="text-lg font-semibold mb-4">Actividad Reciente</h3>
            <div className="space-y-2 text-sm">
              <div className="flex items-center justify-between p-2 bg-gray-50 rounded">
                <span>AshKetchum capturó un Pikachu</span>
                <span className="text-gray-400">2h</span>
              </div>
              <div className="flex items-center justify-between p-2 bg-gray-50 rounded">
                <span>BrockRock completó un intercambio</span>
                <span className="text-gray-400">4h</span>
              </div>
              <div className="flex items-center justify-between p-2 bg-gray-50 rounded">
                <span>MistyWater reportó un avistamiento</span>
                <span className="text-gray-400">6h</span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default FriendsPage;