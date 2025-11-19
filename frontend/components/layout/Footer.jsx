const Footer = () => {
  return (
    <footer className="bg-white border-t border-gray-200 mt-12">
      <div className="max-w-7xl mx-auto py-8 px-4 sm:px-6 lg:px-8">
        <div className="grid grid-cols-1 md:grid-cols-4 gap-8">
          {/* Logo y Descripción */}
          <div className="col-span-1">
            <div className="flex items-center">
              <img className="h-6 w-6" src="/pokeball.png" alt="PokéNetwork" />
              <span className="ml-2 text-lg font-bold text-pokemon-red">
                PokéNetwork
              </span>
            </div>
            <p className="mt-2 text-sm text-gray-500">
              La red social definitiva para entrenadores Pokémon. Conecta, intercambia y explora con otros entrenadores.
            </p>
          </div>

          {/* Enlaces Rápidos */}
          <div>
            <h3 className="text-sm font-semibold text-gray-900 tracking-wider uppercase">
              Plataforma
            </h3>
            <ul className="mt-4 space-y-2">
              <li><a href="/social/feed" className="text-sm text-gray-500 hover:text-gray-900">Social</a></li>
              <li><a href="/trading/marketplace" className="text-sm text-gray-500 hover:text-gray-900">Trading</a></li>
              <li><a href="/geo/map" className="text-sm text-gray-500 hover:text-gray-900">Mapa</a></li>
              <li><a href="/profile" className="text-sm text-gray-500 hover:text-gray-900">Perfil</a></li>
            </ul>
          </div>

          {/* Soporte */}
          <div>
            <h3 className="text-sm font-semibold text-gray-900 tracking-wider uppercase">
              Soporte
            </h3>
            <ul className="mt-4 space-y-2">
              <li><a href="#" className="text-sm text-gray-500 hover:text-gray-900">Centro de Ayuda</a></li>
              <li><a href="#" className="text-sm text-gray-500 hover:text-gray-900">Política de Privacidad</a></li>
              <li><a href="#" className="text-sm text-gray-500 hover:text-gray-900">Términos de Servicio</a></li>
              <li><a href="#" className="text-sm text-gray-500 hover:text-gray-900">Contacto</a></li>
            </ul>
          </div>

          {/* Estadísticas */}
          <div>
            <h3 className="text-sm font-semibold text-gray-900 tracking-wider uppercase">
              Comunidad
            </h3>
            <ul className="mt-4 space-y-1 text-sm text-gray-500">
              <li>+10,000 Entrenadores</li>
              <li>+50,000 Intercambios</li>
              <li>+100,000 Avistamientos</li>
              <li>24/7 Activo</li>
            </ul>
          </div>
        </div>

        <div className="mt-8 pt-8 border-t border-gray-200 text-center">
          <p className="text-sm text-gray-500">
            &copy; 2024 PokéNetwork. No afiliado con The Pokémon Company.
          </p>
        </div>
      </div>
    </footer>
  );
};

export default Footer;