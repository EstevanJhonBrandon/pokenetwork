import { useState, useEffect } from 'react';
import { FaSearch, FaBell, FaUser, FaExchangeAlt, FaMapMarkerAlt, FaHome } from 'react-icons/fa';
import { getCurrentUser, logout } from '../../utils/auth';

const Header = ({ activeModule, onModuleChange }) => {
  const [user, setUser] = useState(null);
  const [showDropdown, setShowDropdown] = useState(false);

  useEffect(() => {
    setUser(getCurrentUser());
  }, []);

  const navigation = [
    { id: 'social', name: 'Social', icon: FaHome },
    { id: 'trading', name: 'Trading', icon: FaExchangeAlt },
    { id: 'geo', name: 'Mapa', icon: FaMapMarkerAlt },
  ];

  return (
    <header className="bg-white shadow-sm border-b border-gray-200 sticky top-0 z-50">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex justify-between items-center h-16">
          {/* Logo */}
          <div className="flex items-center">
            <div className="flex-shrink-0 flex items-center">
              <img 
                className="h-8 w-8" 
                src="/pokeball.png" 
                alt="PokéNetwork" 
              />
              <span className="ml-2 text-xl font-bold text-pokemon-red">
                PokéNetwork
              </span>
            </div>
          </div>

          {/* Navegación Principal */}
          <nav className="hidden md:flex space-x-8">
            {navigation.map((item) => {
              const Icon = item.icon;
              return (
                <button
                  key={item.id}
                  onClick={() => onModuleChange(item.id)}
                  className={`inline-flex items-center px-3 py-2 text-sm font-medium rounded-md transition-colors ${
                    activeModule === item.id
                      ? 'text-pokemon-red bg-red-50'
                      : 'text-gray-500 hover:text-gray-700'
                  }`}
                >
                  <Icon className="mr-2" />
                  {item.name}
                </button>
              );
            })}
          </nav>

          {/* Barra de Búsqueda y Acciones */}
          <div className="flex items-center space-x-4">
            {/* Barra de Búsqueda */}
            <div className="hidden sm:block">
              <div className="relative rounded-md shadow-sm">
                <input
                  type="text"
                  placeholder="Buscar entrenadores..."
                  className="w-64 pl-3 pr-10 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-pokemon-blue focus:border-transparent"
                />
                <div className="absolute inset-y-0 right-0 pr-3 flex items-center">
                  <FaSearch className="text-gray-400" />
                </div>
              </div>
            </div>

            {/* Notificaciones */}
            <button className="relative p-2 text-gray-400 hover:text-gray-500">
              <FaBell className="h-5 w-5" />
              <span className="absolute top-0 right-0 block h-2 w-2 bg-pokemon-red rounded-full"></span>
            </button>

            {/* Perfil de Usuario */}
            <div className="relative">
              <button
                onClick={() => setShowDropdown(!showDropdown)}
                className="flex items-center space-x-2 text-sm rounded-full focus:outline-none focus:ring-2 focus:ring-pokemon-blue"
              >
                <div className="h-8 w-8 bg-pokemon-blue rounded-full flex items-center justify-center">
                  <FaUser className="h-4 w-4 text-white" />
                </div>
                <span className="hidden md:block text-gray-700">
                  {user?.username || 'Entrenador'}
                </span>
              </button>

              {/* Dropdown Menu */}
              {showDropdown && (
                <div className="absolute right-0 mt-2 w-48 bg-white rounded-md shadow-lg py-1 z-50">
                  <a
                    href="/profile"
                    className="block px-4 py-2 text-sm text-gray-700 hover:bg-gray-100"
                  >
                    Mi Perfil
                  </a>
                  <a
                    href="/profile/settings"
                    className="block px-4 py-2 text-sm text-gray-700 hover:bg-gray-100"
                  >
                    Configuración
                  </a>
                  <button
                    onClick={logout}
                    className="block w-full text-left px-4 py-2 text-sm text-gray-700 hover:bg-gray-100"
                  >
                    Cerrar Sesión
                  </button>
                </div>
              )}
            </div>
          </div>
        </div>
      </div>
    </header>
  );
};

export default Header;