import { useState } from 'react';
import { FaFilter, FaPlus, FaSearch } from 'react-icons/fa';
import TradeCard from './TradeCard';
import OfferModal from './OfferModal';

const Marketplace = () => {
  const [activeTab, setActiveTab] = useState('all');
  const [showFilters, setShowFilters] = useState(false);
  const [showOfferModal, setShowOfferModal] = useState(false);
  const [searchTerm, setSearchTerm] = useState('');

  // Datos de ejemplo
  const trades = [
    {
      id: 1,
      userOffer: { username: 'AshKetchum' },
      userReceive: { username: 'MistyWater' },
      pokemonOffer: { id: 25, name: 'pikachu', level: 18, types: ['electric'] },
      pokemonReceive: { id: 7, name: 'squirtle', level: 16, types: ['water'] },
      status: 'pending',
      createdAt: '2024-01-15T10:30:00Z',
      isOwn: false
    },
    {
      id: 2,
      userOffer: { username: 'BrockRock' },
      userReceive: { username: 'AshKetchum' },
      pokemonOffer: { id: 95, name: 'onix', level: 22, types: ['rock', 'ground'] },
      pokemonReceive: { id: 4, name: 'charmander', level: 20, types: ['fire'] },
      status: 'completed',
      createdAt: '2024-01-14T15:45:00Z',
      completedAt: '2024-01-14T16:30:00Z',
      isOwn: false
    }
  ];

  const userPokemon = [
    { id: 1, name: 'bulbasaur', level: 15 },
    { id: 4, name: 'charmander', level: 18 },
    { id: 7, name: 'squirtle', level: 16 },
    { id: 25, name: 'pikachu', level: 20 }
  ];

  const filteredTrades = trades.filter(trade => {
    if (activeTab === 'all') return true;
    return trade.status === activeTab;
  });

  const handleAcceptTrade = (tradeId) => {
    console.log('Aceptar intercambio:', tradeId);
    // Lógica para aceptar intercambio
  };

  const handleRejectTrade = (tradeId) => {
    console.log('Rechazar intercambio:', tradeId);
    // Lógica para rechazar intercambio
  };

  const handleSubmitOffer = (offerData) => {
    console.log('Oferta enviada:', offerData);
    // Lógica para enviar oferta
  };

  return (
    <div className="space-y-6">
      {/* Header del Marketplace */}
      <div className="card">
        <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between space-y-4 sm:space-y-0">
          <div>
            <h1 className="text-2xl font-bold text-gray-900">Marketplace</h1>
            <p className="text-gray-600">Intercambia Pokémon con otros entrenadores</p>
          </div>
          <button
            onClick={() => setShowOfferModal(true)}
            className="btn-primary flex items-center space-x-2"
          >
            <FaPlus className="h-4 w-4" />
            <span>Nueva Oferta</span>
          </button>
        </div>
      </div>

      {/* Filtros y Búsqueda */}
      <div className="card">
        <div className="flex flex-col sm:flex-row sm:items-center space-y-4 sm:space-y-0 sm:space-x-4">
          {/* Barra de Búsqueda */}
          <div className="flex-1 relative">
            <input
              type="text"
              placeholder="Buscar Pokémon o entrenadores..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="input-field pl-10"
            />
            <FaSearch className="absolute left-3 top-3 text-gray-400" />
          </div>

          {/* Botón Filtros */}
          <button
            onClick={() => setShowFilters(!showFilters)}
            className="flex items-center space-x-2 px-4 py-2 border border-gray-300 rounded-lg hover:bg-gray-50"
          >
            <FaFilter className="h-4 w-4" />
            <span>Filtros</span>
          </button>
        </div>

        {/* Filtros Expandidos */}
        {showFilters && (
          <div className="mt-4 p-4 bg-gray-50 rounded-lg">
            <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Tipo de Pokémon
                </label>
                <select className="input-field">
                  <option value="">Todos los tipos</option>
                  <option value="fire">Fuego</option>
                  <option value="water">Agua</option>
                  <option value="electric">Eléctrico</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Nivel Mínimo
                </label>
                <input type="number" className="input-field" placeholder="1" />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Ordenar por
                </label>
                <select className="input-field">
                  <option value="newest">Más recientes</option>
                  <option value="oldest">Más antiguos</option>
                  <option value="level">Nivel</option>
                </select>
              </div>
            </div>
          </div>
        )}
      </div>

      {/* Pestañas */}
      <div className="border-b border-gray-200">
        <nav className="flex space-x-8">
          {[
            { id: 'all', name: 'Todos', count: trades.length },
            { id: 'pending', name: 'Pendientes', count: trades.filter(t => t.status === 'pending').length },
            { id: 'completed', name: 'Completados', count: trades.filter(t => t.status === 'completed').length },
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
              ? 'Sé el primero en crear una oferta de intercambio.'
              : `No hay intercambios ${activeTab} en este momento.`
            }
          </p>
          {activeTab === 'all' && (
            <button
              onClick={() => setShowOfferModal(true)}
              className="btn-primary"
            >
              Crear Primera Oferta
            </button>
          )}
        </div>
      )}

      {/* Modal de Oferta */}
      <OfferModal
        isOpen={showOfferModal}
        onClose={() => setShowOfferModal(false)}
        onSubmit={handleSubmitOffer}
        userPokemon={userPokemon}
      />
    </div>
  );
};

export default Marketplace;