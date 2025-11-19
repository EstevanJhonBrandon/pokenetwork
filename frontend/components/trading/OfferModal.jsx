import { useState, useEffect } from 'react';
import { FaTimes, FaSearch } from 'react-icons/fa';

const OfferModal = ({ isOpen, onClose, onSubmit, userPokemon }) => {
  const [step, setStep] = useState(1);
  const [selectedOffer, setSelectedOffer] = useState(null);
  const [selectedReceive, setSelectedReceive] = useState(null);
  const [searchTerm, setSearchTerm] = useState('');
  const [targetUser, setTargetUser] = useState('');

  const filteredPokemon = userPokemon.filter(pokemon =>
    pokemon.name.toLowerCase().includes(searchTerm.toLowerCase())
  );

  const resetForm = () => {
    setStep(1);
    setSelectedOffer(null);
    setSelectedReceive(null);
    setSearchTerm('');
    setTargetUser('');
  };

  const handleClose = () => {
    resetForm();
    onClose();
  };

  const handleSubmit = () => {
    if (selectedOffer && selectedReceive && targetUser) {
      onSubmit({
        pokemonOffer: selectedOffer,
        pokemonReceive: selectedReceive,
        targetUser: targetUser
      });
      handleClose();
    }
  };

  if (!isOpen) return null;

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
      <div className="bg-white rounded-xl max-w-md w-full max-h-[90vh] overflow-y-auto">
        {/* Header */}
        <div className="flex items-center justify-between p-6 border-b border-gray-200">
          <h2 className="text-xl font-semibold">
            {step === 1 ? 'Seleccionar Pokémon a Ofrecer' : 
             step === 2 ? 'Seleccionar Pokémon Deseado' : 
             'Completar Intercambio'}
          </h2>
          <button
            onClick={handleClose}
            className="text-gray-400 hover:text-gray-600"
          >
            <FaTimes className="h-5 w-5" />
          </button>
        </div>

        {/* Contenido */}
        <div className="p-6">
          {step === 1 && (
            <>
              <p className="text-gray-600 mb-4">
                Selecciona el Pokémon que quieres ofrecer en el intercambio.
              </p>
              
              {/* Búsqueda */}
              <div className="relative mb-4">
                <input
                  type="text"
                  placeholder="Buscar Pokémon..."
                  value={searchTerm}
                  onChange={(e) => setSearchTerm(e.target.value)}
                  className="input-field pl-10"
                />
                <FaSearch className="absolute left-3 top-3 text-gray-400" />
              </div>

              {/* Lista de Pokémon */}
              <div className="grid grid-cols-3 gap-3 max-h-64 overflow-y-auto">
                {filteredPokemon.map((pokemon) => (
                  <button
                    key={pokemon.id}
                    onClick={() => {
                      setSelectedOffer(pokemon);
                      setStep(2);
                    }}
                    className={`p-3 border rounded-lg text-center hover:shadow-md transition-all ${
                      selectedOffer?.id === pokemon.id 
                        ? 'border-pokemon-blue bg-blue-50' 
                        : 'border-gray-200'
                    }`}
                  >
                    <img
                      src={`https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/${pokemon.id}.png`}
                      alt={pokemon.name}
                      className="h-12 w-12 mx-auto mb-2"
                    />
                    <span className="text-xs font-medium capitalize block">
                      {pokemon.name}
                    </span>
                    <span className="text-xs text-gray-500">Nvl. {pokemon.level}</span>
                  </button>
                ))}
              </div>
            </>
          )}

          {step === 2 && (
            <>
              <p className="text-gray-600 mb-4">
                ¿Qué Pokémon te gustaría recibir a cambio de tu {selectedOffer?.name}?
              </p>
              
              <div className="mb-4">
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Nombre del Pokémon deseado
                </label>
                <input
                  type="text"
                  placeholder="Ej: Pikachu, Charmander..."
                  value={selectedReceive?.name || ''}
                  onChange={(e) => setSelectedReceive({ 
                    id: 0, 
                    name: e.target.value,
                    level: 1 
                  })}
                  className="input-field"
                />
              </div>

              <div className="flex space-x-3">
                <button
                  onClick={() => setStep(1)}
                  className="flex-1 bg-gray-500 hover:bg-gray-600 text-white py-2 px-4 rounded-lg transition-colors"
                >
                  Atrás
                </button>
                <button
                  onClick={() => setStep(3)}
                  disabled={!selectedReceive?.name}
                  className="flex-1 btn-primary disabled:bg-gray-400 disabled:cursor-not-allowed"
                >
                  Continuar
                </button>
              </div>
            </>
          )}

          {step === 3 && (
            <>
              <p className="text-gray-600 mb-4">
                Especifica el entrenador con quien quieres intercambiar.
              </p>
              
              <div className="mb-6">
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Nombre de usuario del entrenador
                </label>
                <input
                  type="text"
                  placeholder="Ej: AshKetchum"
                  value={targetUser}
                  onChange={(e) => setTargetUser(e.target.value)}
                  className="input-field"
                />
              </div>

              {/* Resumen del Intercambio */}
              <div className="bg-gray-50 rounded-lg p-4 mb-6">
                <h4 className="font-semibold mb-3 text-center">Resumen del Intercambio</h4>
                <div className="flex items-center justify-between">
                  <div className="text-center">
                    <img
                      src={`https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/${selectedOffer.id}.png`}
                      alt={selectedOffer.name}
                      className="h-16 w-16 mx-auto"
                    />
                    <span className="text-sm font-medium capitalize">{selectedOffer.name}</span>
                    <p className="text-xs text-gray-500">Nvl. {selectedOffer.level}</p>
                  </div>
                  
                  <div className="text-2xl text-pokemon-yellow">⇄</div>
                  
                  <div className="text-center">
                    <div className="h-16 w-16 mx-auto bg-gray-200 rounded-full flex items-center justify-center">
                      <span className="text-xs text-gray-600">?</span>
                    </div>
                    <span className="text-sm font-medium capitalize">{selectedReceive.name}</span>
                    <p className="text-xs text-gray-500">Nvl. ?</p>
                  </div>
                </div>
              </div>

              <div className="flex space-x-3">
                <button
                  onClick={() => setStep(2)}
                  className="flex-1 bg-gray-500 hover:bg-gray-600 text-white py-2 px-4 rounded-lg transition-colors"
                >
                  Atrás
                </button>
                <button
                  onClick={handleSubmit}
                  disabled={!targetUser}
                  className="flex-1 btn-primary disabled:bg-gray-400 disabled:cursor-not-allowed"
                >
                  Enviar Oferta
                </button>
              </div>
            </>
          )}
        </div>
      </div>
    </div>
  );
};

export default OfferModal;