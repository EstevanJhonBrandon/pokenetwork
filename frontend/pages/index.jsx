import { useState, useEffect } from 'react';
import Head from 'next/head';
import Header from '../components/layout/Header';
import Sidebar from '../components/layout/Sidebar';
import Footer from '../components/layout/Footer';
import SocialFeed from './social/feed';
import TradingPanel from '../components/trading/Marketplace';
import MapPreview from '../components/geo/Map';
import FriendList from '../components/social/FriendList';
import Chat from '../components/social/Chat';
import { getCurrentUser } from '../utils/auth';

export default function HomePage() {
  const [activeModule, setActiveModule] = useState('social');
  const [user, setUser] = useState(null);
  const [isChatOpen, setIsChatOpen] = useState(false);

  useEffect(() => {
    setUser(getCurrentUser());
  }, []);

  // Datos de ejemplo para el usuario
  const userData = user || {
    username: 'Entrenador',
    level: 5,
    pokemonCount: 23,
    tradesCount: 8,
    friendsCount: 12,
    reputation: 85
  };

  const renderMainContent = () => {
    switch (activeModule) {
      case 'social':
        return <SocialFeed />;
      case 'trading':
        return <TradingPanel />;
      case 'geo':
        return <MapPreview />;
      default:
        return <SocialFeed />;
    }
  };

  const renderSidebarContent = () => {
    switch (activeModule) {
      case 'social':
        return <FriendList friends={[]} onAddFriend={() => {}} />;
      case 'trading':
        return (
          <div className="card">
            <h3 className="font-semibold mb-4">Intercambios Rápidos</h3>
            <p className="text-sm text-gray-600">
              Configura intercambios automáticos basados en tus preferencias.
            </p>
          </div>
        );
      case 'geo':
        return (
          <div className="card">
            <h3 className="font-semibold mb-4">Ubicaciones Populares</h3>
            <p className="text-sm text-gray-600">
              Lugares con mayor actividad Pokémon reportada.
            </p>
          </div>
        );
      default:
        return <FriendList friends={[]} onAddFriend={() => {}} />;
    }
  };

  return (
    <>
      <Head>
        <title>PokéNetwork - La red social para entrenadores Pokémon</title>
        <meta name="description" content="Conecta, intercambia y explora con entrenadores Pokémon de todo el mundo" />
        <link rel="icon" href="/pokeball.ico" />
      </Head>

      <div className="min-h-screen bg-gradient-to-br from-blue-50 to-green-50 flex flex-col">
        <Header activeModule={activeModule} onModuleChange={setActiveModule} />
        
        <main className="flex-1">
          <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-6">
            <div className="grid grid-cols-1 lg:grid-cols-4 gap-6">
              {/* Sidebar Izquierda */}
              <div className="lg:col-span-1">
                <Sidebar user={userData} />
              </div>
              
              {/* Contenido Principal */}
              <div className="lg:col-span-2">
                {renderMainContent()}
              </div>
              
              {/* Sidebar Derecha */}
              <div className="lg:col-span-1">
                {renderSidebarContent()}
                
                {/* Widgets Comunes */}
                <div className="space-y-4 mt-6">
                  <div className="card">
                    <h4 className="font-semibold mb-3">Eventos Destacados</h4>
                    <div className="space-y-2 text-sm">
                      <div className="flex items-center justify-between p-2 bg-yellow-50 rounded">
                        <span>Caza de Pikachu</span>
                        <button className="text-xs bg-yellow-500 text-white px-2 py-1 rounded">
                          Unirse
                        </button>
                      </div>
                      <div className="flex items-center justify-between p-2 bg-blue-50 rounded">
                        <span>Torneo Local</span>
                        <button className="text-xs bg-blue-500 text-white px-2 py-1 rounded">
                          Info
                        </button>
                      </div>
                    </div>
                  </div>
                  
                  <div className="card">
                    <h4 className="font-semibold mb-3">Estadísticas Globales</h4>
                    <div className="space-y-2 text-sm text-gray-600">
                      <div className="flex justify-between">
                        <span>Entrenadores Activos</span>
                        <span className="font-medium">10,247</span>
                      </div>
                      <div className="flex justify-between">
                        <span>Intercambios Hoy</span>
                        <span className="font-medium">856</span>
                      </div>
                      <div className="flex justify-between">
                        <span>Avistamientos</span>
                        <span className="font-medium">2,134</span>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </main>

        <Footer />
        
        {/* Chat Flotante */}
        <Chat isOpen={isChatOpen} onClose={() => setIsChatOpen(false)} />
        
        {/* Botón de Chat */}
        <button
          onClick={() => setIsChatOpen(true)}
          className="fixed bottom-4 right-4 h-12 w-12 bg-pokemon-blue text-white rounded-full shadow-lg flex items-center justify-center hover:bg-blue-600 transition-colors"
        >
          💬
        </button>
      </div>
    </>
  );
}