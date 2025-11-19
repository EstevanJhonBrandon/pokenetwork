import { useState } from 'react';
import { FaUsers, FaPlus, FaSearch } from 'react-icons/fa';

const GroupsPage = () => {
  const [groups, setGroups] = useState([
    {
      id: 1,
      name: 'Cazadores de Legendarios',
      description: 'Grupo dedicado a la caza y intercambio de Pokémon legendarios',
      members: 1247,
      image: '/group-legendarios.jpg',
      isMember: true,
      recentActivity: 'Nuevo avistamiento de Mewtwo reportado'
    },
    {
      id: 2,
      name: 'Intercambios Kanto',
      description: 'Especialistas en Pokémon de la región Kanto',
      members: 856,
      image: '/group-kanto.jpg',
      isMember: false,
      recentActivity: 'Evento de intercambio este sábado'
    },
    {
      id: 3,
      name: 'Investigadores Pokémon',
      description: 'Compartimos descubrimientos y datos sobre Pokémon',
      members: 542,
      image: '/group-investigadores.jpg',
      isMember: true,
      recentActivity: 'Nuevo estudio sobre evoluciones'
    }
  ]);

  const [showCreateModal, setShowCreateModal] = useState(false);

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="card">
        <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between space-y-4 sm:space-y-0">
          <div>
            <h1 className="text-2xl font-bold text-gray-900">Grupos</h1>
            <p className="text-gray-600">
              Únete a comunidades de entrenadores con intereses similares
            </p>
          </div>
          <button
            onClick={() => setShowCreateModal(true)}
            className="btn-primary flex items-center space-x-2"
          >
            <FaPlus className="h-4 w-4" />
            <span>Crear Grupo</span>
          </button>
        </div>
      </div>

      {/* Búsqueda y Filtros */}
      <div className="card">
        <div className="flex flex-col sm:flex-row sm:items-center space-y-4 sm:space-y-0 sm:space-x-4">
          <div className="flex-1 relative">
            <input
              type="text"
              placeholder="Buscar grupos..."
              className="input-field pl-10"
            />
            <FaSearch className="absolute left-3 top-3 text-gray-400" />
          </div>
          <select className="input-field sm:w-48">
            <option value="">Todos los grupos</option>
            <option value="member">Mis grupos</option>
            <option value="popular">Populares</option>
            <option value="new">Nuevos</option>
          </select>
        </div>
      </div>

      {/* Lista de Grupos */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {groups.map((group) => (
          <div key={group.id} className="card hover:shadow-md transition-shadow">
            {/* Imagen del Grupo */}
            <div className="h-32 bg-gradient-to-r from-blue-400 to-purple-500 rounded-lg mb-4 flex items-center justify-center">
              <FaUsers className="h-12 w-12 text-white" />
            </div>

            {/* Información del Grupo */}
            <h3 className="font-semibold text-lg text-gray-900 mb-2">
              {group.name}
            </h3>
            <p className="text-gray-600 text-sm mb-3 line-clamp-2">
              {group.description}
            </p>

            {/* Estadísticas */}
            <div className="flex items-center justify-between text-sm text-gray-500 mb-4">
              <div className="flex items-center space-x-1">
                <FaUsers className="h-4 w-4" />
                <span>{group.members.toLocaleString()} miembros</span>
              </div>
              {group.isMember && (
                <span className="bg-green-100 text-green-800 px-2 py-1 rounded-full text-xs">
                  Miembro
                </span>
              )}
            </div>

            {/* Actividad Reciente */}
            <div className="text-xs text-gray-500 mb-4 p-2 bg-gray-50 rounded">
              {group.recentActivity}
            </div>

            {/* Acciones */}
            <div className="flex space-x-2">
              {group.isMember ? (
                <>
                  <button className="flex-1 bg-pokemon-blue hover:bg-blue-600 text-white py-2 px-3 rounded-lg text-sm transition-colors">
                    Ver Grupo
                  </button>
                  <button className="flex-1 bg-gray-500 hover:bg-gray-600 text-white py-2 px-3 rounded-lg text-sm transition-colors">
                    Salir
                  </button>
                </>
              ) : (
                <button className="flex-1 btn-primary py-2 text-sm">
                  Unirse
                </button>
              )}
            </div>
          </div>
        ))}
      </div>

      {/* Estado Vacío */}
      {groups.length === 0 && (
        <div className="text-center py-12">
          <div className="text-gray-400 text-6xl mb-4">👥</div>
          <h3 className="text-lg font-medium text-gray-900 mb-2">
            No hay grupos disponibles
          </h3>
          <p className="text-gray-500 mb-4">
            Crea el primer grupo y comienza una comunidad.
          </p>
          <button
            onClick={() => setShowCreateModal(true)}
            className="btn-primary"
          >
            Crear Primer Grupo
          </button>
        </div>
      )}
    </div>
  );
};

export default GroupsPage;