import { useState } from 'react';
import { FaSearch, FaFilter, FaPlus } from 'react-icons/fa';

const OffersPage = () => {
  const [offers, setOffers] = useState([
    {
      id: 1,
      user: { username: 'AshKetchum', reputation: 95 },
      pokemonOffer: { id: 25, name: 'pikachu', level: 22, types: ['electric'], iv: 89 },
      pokemonWanted: [{ id: 7, name: 'squirtle' }, { id: 4, name: 'charmander' }],
      description: 'Busco Pokémon iniciales de Kanto en buen estado',
      created: new Date(Date.now() - 2 * 60 * 60 * 1000)
    },
    {
      id: 2,
      user: { username: 'MistyWater', reputation: 88 },
      pokemonOffer: { id: 54, name: 'psyduck', level: 25, types: ['water'], iv: 92 },
      pokemonWanted: [{ id: 133, name: 'eevee' }, { id: 37, name: 'vulpix' }],
      description: 'Interesada en Pokémon de tipo normal o fuego',
      created: new Date(Date.now() - 4 * 60 * 60 * 1000)
    },
    {
      id: 3,
      user: { username: 'BrockRock', reputation: 91 },
      pokemonOffer: { id: 95, name: 'onix', level: 28, types: ['rock', 'ground'], iv: 85 },
      pokemonWanted: [{ id: 6, name: 'charizard' }, { id: 149, name: 'dragonite' }],
      description: 'Busco Pokémon voladores o dragones para mi equipo',
      created: new Date(Date.now() - 6 * 60 * 60 * 1000)
    }
  ]);

  const [filters, setFilters] = useState({
    type: '',
    minLevel: '',
    maxLevel: '',
    minIV: ''
  });

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="card">
        <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between space-y-4 sm:space-y-0">
          <div>
            <h1 className="text-2xl font-bold text-gray-900">Ofertas de Intercambio</h1>
            <p className="text-gray-600">
              Explora ofertas específicas de otros entrenadores
            </p>
          </div>
          <button className="btn-primary flex items-center space-x-2">
            <FaPlus className="h-4 w-4" />
            <span>Crear Oferta</span>
          </button>
        </div>
      </div>

      {/* Filtros */}
      <div className="card">
        <div className="flex flex-col lg:flex-row lg:items-end space-y-4 lg:space-y-0 lg:space-x-4">
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 flex-1">
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">
                Tipo Pokémon
              </label>
              <select 
                value={filters.type}
                onChange={(e) => setFilters({...filters, type: e.target.value})}
                className="input-field"
              >
                <option value="">Todos los tipos</option>
                <option value="fire">Fuego</option>
                <option value="water">Agua</option>
                <option value="electric">Eléctrico</option>
                <option value="grass">Planta</option>
              </select>
            </div>
            
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">
                Nivel Mínimo
              </label>
              <input
                type="number"
                value={filters.minLevel}
                onChange={(e) => setFilters({...filters, minLevel: e.target.value})}
                className="input-field"
                placeholder="1"
              />
            </div>
            
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">
                Nivel Máximo
              </label>
              <input
                type="number"
                value={filters.maxLevel}
                onChange={(e) => setFilters({...filters, maxLevel: e.target.value})}
                className="input-field"
                placeholder="100"
              />
            </div>
            
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">
                IV Mínimo
              </label>
              <input
                type="number"
                value={filters.minIV}
                onChange={(e) => setFilters({...filters, minIV: e.target.value})}
                className="input-field"
                placeholder="0"
                min="0"
                max="100"
              />
            </div>
          </div>
          
          <div className="flex space-x-2">
            <button className="flex items-center space-x-2 px-4 py-2 bg-gray-500 hover:bg-gray-600 text-white rounded-lg transition-colors">
              <FaFilter className="h-4 w-4" />
              <span>Aplicar</span>
            </button>
            <button 
              onClick={() => setFilters({ type: '', minLevel: '', maxLevel: '', minIV: '' })}
              className="px-4 py-2 border border-gray-300 rounded-lg hover:bg-gray-50"
            >
              Limpiar
            </button>
          </div>
        </div>
      </div>

      {/* Lista de Ofertas */}
      <div className="space-y-4">
        {offers.map((offer) => (
          <div key={offer.id} className="card hover:shadow-md transition-shadow">
            <div className="flex flex-col lg:flex-row lg:items-start space-y-4 lg:space-y-0 lg:space-x-6">
              {/* Información del Usuario */}
              <div className="flex items-center space-x-3 lg:w-48">
                <div className="h-12 w-12 bg-pokemon-blue rounded-full flex items-center justify-center flex-shrink-0">
                  <span className="text-white font-medium">
                    {offer.user.username.charAt(0)}
                  </span>
                </div>
                <div>
                  <h4 className="font-semibold text-gray-900">{offer.user.username}</h4>
                  <p className="text-sm text-gray-500">{offer.user.reputation} ★</p>
                </div>
              </div>

              {/* Pokémon Ofrecido */}
              <div className="flex-1">
                <div className="flex items-center space-x-4">
                  <div className="text-center">
                    <img
                      src={`https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/${offer.pokemonOffer.id}.png`}
                      alt={offer.pokemonOffer.name}
                      className="h-16 w-16 mx-auto"
                    />
                    <span className="text-sm font-medium capitalize block mt-1">
                      {offer.pokemonOffer.name}
                    </span>
                    <div className="text-xs text-gray-500">
                      Nvl. {offer.pokemonOffer.level} • IV {offer.pokemonOffer.iv}%
                    </div>
                  </div>

                  <div className="flex-1">
                    <p className="text-gray-700 mb-2">{offer.description}</p>
                    
                    <div className="flex items-center space-x-2 text-sm text-gray-600">
                      <span>Busca:</span>
                      {offer.pokemonWanted.map((pokemon, index) => (
                        <span key={index} className="bg-gray-100 px-2 py-1 rounded capitalize">
                          {pokemon.name}
                        </span>
                      ))}
                    </div>
                  </div>
                </div>
              </div>

              {/* Acciones */}
              <div className="lg:w-32 flex lg:flex-col space-x-2 lg:space-x-0 lg:space-y-2">
                <button className="flex-1 lg:flex-none btn-primary text-sm py-2 px-3">
                  Ofrecer
                </button>
                <button className="flex-1 lg:flex-none bg-gray-500 hover:bg-gray-600 text-white text-sm py-2 px-3 rounded-lg transition-colors">
                  Chat
                </button>
              </div>
            </div>

            {/* Tiempo */}
            <div className="mt-3 pt-3 border-t border-gray-200 text-xs text-gray-500">
              Publicado {offer.created.toLocaleDateString()} a las {offer.created.toLocaleTimeString()}
            </div>
          </div>
        ))}
      </div>

      {/* Estado Vacío */}
      {offers.length === 0 && (
        <div className="text-center py-12">
          <div className="text-gray-400 text-6xl mb-4">🎣</div>
          <h3 className="text-lg font-medium text-gray-900 mb-2">
            No hay ofertas disponibles
          </h3>
          <p className="text-gray-500 mb-4">
            No se encontraron ofertas que coincidan con tus filtros.
          </p>
          <button 
            onClick={() => setFilters({ type: '', minLevel: '', maxLevel: '', minIV: '' })}
            className="btn-primary"
          >
            Limpiar Filtros
          </button>
        </div>
      )}
    </div>
  );
};

export default OffersPage;