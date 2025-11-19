import { useState } from 'react';
import TradeCard from '../../components/trading/TradeCard';

const MyTradesPage = () => {
  const [activeTab, setActiveTab] = useState('pending');

  const myTrades = [
    {
      id: 1,
      userOffer: { username: 'Yo' },
      userReceive: { username: 'AshKetchum' },
      pokemonOffer: { id: 25, name: 'pikachu', level: 18, types: ['electric'] },
      pokemonReceive: { id: 7, name: 'squirtle', level: 16, types: ['water'] },
      status: 'pending',
      createdAt: '2024-01-15T10:30:00Z',
      isOwn: true
    },
    {
      id: 2,
      userOffer: { username: 'MistyWater' },
      userReceive: { username: 'Yo' },
      pokemonOffer: { id: 54, name: 'psyduck', level: 20, types: ['water'] },
      pokemonReceive: { id: 1, name: 'bulbasaur', level: 15, types: ['grass', 'poison'] },
      status: 'pending',
      createdAt: '2024-01-14T15:45:00Z',
      isOwn: false
    },
    {
      id: 3,
      userOffer: { username: 'Yo' },
      userReceive: { username: 'BrockRock' },
      pokemonOffer: { id: 4, name: 'charmander', level: 19, types: ['fire'] },
      pokemonReceive: { id: 74, name: 'geodude', level: 17, types: ['rock', 'ground'] },
      status: 'completed',
      createdAt: '2024-01-13T09:20:00Z',
      completedAt: '2024-01-13T10:15:00Z',
      isOwn: true
    }
  ];

  const filteredTrades = myTrades.filter(trade => 
    activeTab === 'all' ? true : trade.status === activeTab
  );

  const handleAcceptTrade = (tradeId) => {
    console.log('Aceptar intercambio:', tradeId);
    // Lógica para aceptar intercambio
  };

  const handleRejectTrade = (tradeId) => {
    console.log('Rechazar intercambio:', tradeId);
    // Lógica para rechazar intercambio
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="card">
        <h1 className="text-2xl font-bold text-gray-900">Mis Intercambios</h1>
        <p className="text-gray-600">
          Gestiona tus ofertas de intercambio activas y historial
        </p>
      </div>

      {/* Pestañas */}
      <div className="border-b border-gray-200">
        <nav className="flex space-x-8">
          {[
            { id: 'all', name: 'Todos', count: myTrades.length },
            { id: 'pending', name: 'Pendientes', count: myTrades.filter(t => t.status === 'pending').length },
            { id: 'completed', name: 'Completados', count: myTrades.filter(t => t.status === 'completed').length },
            { id: 'rejected', name: 'Rechazados', count: myTrades.filter(t => t.status === 'rejected').length },
          ].map((tab) => (
            <button
              key={tab.id}
              onClick={() => setActiveTab(tab.id)}
              className={`py-2 px-1 border-b-2 font-medium text-sm ${
                activeTab === tab.id
                  ? 'border-pokemon-red text-pokemon-red'
                  : 'border-transparent text-gray-500 hover:text-gray-700'
              }`}
            >
              {tab.name}
              <span className="ml-2 bg-gray-100 text-gray-900 py-0.5 px-2 rounded-full text-xs">
                {tab.count}
              </span>
            </button>
          ))}
        </nav>
      </div>

      {/* Lista de Intercambios */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {filteredTrades.map((trade) => (
          <TradeCard
            key={trade.id}
            trade={trade}
            onAccept={handleAcceptTrade}
            onReject={handleRejectTrade}
          />
        ))}
      </div>

      {/* Estado Vacío */}
      {filteredTrades.length === 0 && (
        <div className="text-center py-12">
          <div className="text-gray-400 text-6xl mb-4">🎣</div>
          <h3 className="text-lg font-medium text-gray-900 mb-2">
            No hay intercambios {activeTab !== 'all' ? activeTab : ''}
          </h3>
          <p className="text-gray-500 mb-4">
            {activeTab === 'all' 
              ? 'Comienza creando tu primera oferta de intercambio.'
              : `No tienes intercambios ${activeTab} en este momento.`
            }
          </p>
          {activeTab === 'all' && (
            <a
              href="/trading/marketplace"
              className="btn-primary"
            >
              Crear Intercambio
            </a>
          )}
        </div>
      )}

      {/* Estadísticas */}
      <div className="card">
        <h3 className="text-lg font-semibold mb-4">Estadísticas de Intercambios</h3>
        <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
          <div className="text-center p-4 bg-blue-50 rounded-lg">
            <div className="text-2xl font-bold text-pokemon-blue">
              {myTrades.length}
            </div>
            <div className="text-sm text-gray-600">Total</div>
          </div>
          <div className="text-center p-4 bg-green-50 rounded-lg">
            <div className="text-2xl font-bold text-pokemon-green">
              {myTrades.filter(t => t.status === 'completed').length}
            </div>
            <div className="text-sm text-gray-600">Completados</div>
          </div>
          <div className="text-center p-4 bg-yellow-50 rounded-lg">
            <div className="text-2xl font-bold text-pokemon-yellow">
              {myTrades.filter(t => t.status === 'pending').length}
            </div>
            <div className="text-sm text-gray-600">Pendientes</div>
          </div>
          <div className="text-center p-4 bg-red-50 rounded-lg">
            <div className="text-2xl font-bold text-pokemon-red">
              {myTrades.filter(t => t.status === 'rejected').length}
            </div>
            <div className="text-sm text-gray-600">Rechazados</div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default MyTradesPage;