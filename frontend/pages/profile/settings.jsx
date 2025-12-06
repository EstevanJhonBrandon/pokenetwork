import { useState } from 'react';
import { FaUser, FaBell, FaShieldAlt, FaPalette } from 'react-icons/fa';

const SettingsPage = () => {
  const [activeTab, setActiveTab] = useState('profile');
  const [settings, setSettings] = useState({
    profile: {
      username: 'AshKetchum',
      email: 'ash@pokemon.com',
      bio: 'Entrenador Pokémon apasionado por los Pokémon eléctricos.',
      region: 'Kanto',
      team: 'Valor',
      showEmail: false,
      showLocation: true
    },
    notifications: {
      tradeRequests: true,
      tradeUpdates: true,
      friendRequests: true,
      eventInvites: true,
      nearbyPokemon: true,
      communityUpdates: false
    },
    privacy: {
      profileVisibility: 'public',
      tradeHistory: 'friends',
      friendList: 'public',
      onlineStatus: 'public'
    },
    appearance: {
      theme: 'light',
      language: 'es',
      compactMode: false
    }
  });

  const handleSave = (section) => {
    console.log(`Guardando configuración de ${section}:`, settings[section]);
    // Aquí iría la llamada a la API para guardar la configuración
  };

  const renderProfileSettings = () => (
    <div className="space-y-6">
      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-2">
            Nombre de usuario
          </label>
          <input
            type="text"
            value={settings.profile.username}
            onChange={(e) => setSettings({
              ...settings,
              profile: { ...settings.profile, username: e.target.value }
            })}
            className="input-field"
          />
        </div>
        
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-2">
            Email
          </label>
          <input
            type="email"
            value={settings.profile.email}
            onChange={(e) => setSettings({
              ...settings,
              profile: { ...settings.profile, email: e.target.value }
            })}
            className="input-field"
          />
        </div>
      </div>

      <div>
        <label className="block text-sm font-medium text-gray-700 mb-2">
          Biografía
        </label>
        <textarea
          value={settings.profile.bio}
          onChange={(e) => setSettings({
            ...settings,
            profile: { ...settings.profile, bio: e.target.value }
          })}
          className="input-field h-24"
          maxLength={500}
        />
        <div className="text-sm text-gray-500 mt-1">
          {settings.profile.bio.length}/500 caracteres
        </div>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-2">
            Región
          </label>
          <select
            value={settings.profile.region}
            onChange={(e) => setSettings({
              ...settings,
              profile: { ...settings.profile, region: e.target.value }
            })}
            className="input-field"
          >
            <option value="Kanto">Kanto</option>
            <option value="Johto">Johto</option>
            <option value="Hoenn">Hoenn</option>
            <option value="Sinnoh">Sinnoh</option>
          </select>
        </div>
        
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-2">
            Equipo
          </label>
          <select
            value={settings.profile.team}
            onChange={(e) => setSettings({
              ...settings,
              profile: { ...settings.profile, team: e.target.value }
            })}
            className="input-field"
          >
            <option value="Valor">Valor</option>
            <option value="Mystic">Mystic</option>
            <option value="Instinct">Instinct</option>
          </select>
        </div>
      </div>

      <div className="space-y-3">
        <h4 className="font-medium text-gray-900">Preferencias de Visibilidad</h4>
        <div className="flex items-center justify-between">
          <span className="text-sm text-gray-700">Mostrar email en perfil</span>
          <label className="relative inline-flex items-center cursor-pointer">
            <input
              type="checkbox"
              checked={settings.profile.showEmail}
              onChange={(e) => setSettings({
                ...settings,
                profile: { ...settings.profile, showEmail: e.target.checked }
              })}
              className="sr-only peer"
            />
            <div className="w-11 h-6 bg-gray-200 peer-focus:outline-none rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-gray-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-pokemon-blue"></div>
          </label>
        </div>
        
        <div className="flex items-center justify-between">
          <span className="text-sm text-gray-700">Mostrar ubicación en publicaciones</span>
          <label className="relative inline-flex items-center cursor-pointer">
            <input
              type="checkbox"
              checked={settings.profile.showLocation}
              onChange={(e) => setSettings({
                ...settings,
                profile: { ...settings.profile, showLocation: e.target.checked }
              })}
              className="sr-only peer"
            />
            <div className="w-11 h-6 bg-gray-200 peer-focus:outline-none rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-gray-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-pokemon-blue"></div>
          </label>
        </div>
      </div>

      <button
        onClick={() => handleSave('profile')}
        className="btn-primary"
      >
        Guardar Cambios de Perfil
      </button>
    </div>
  );

  const renderNotificationSettings = () => (
    <div className="space-y-6">
      <h3 className="text-lg font-semibold">Preferencias de Notificaciones</h3>
      
      <div className="space-y-4">
        {Object.entries(settings.notifications).map(([key, value]) => (
          <div key={key} className="flex items-center justify-between p-4 border border-gray-200 rounded-lg">
            <div>
              <h4 className="font-medium text-gray-900 capitalize">
                {key.replace(/([A-Z])/g, ' $1').toLowerCase()}
              </h4>
              <p className="text-sm text-gray-600">
                Recibir notificaciones para {key.replace(/([A-Z])/g, ' $1').toLowerCase()}
              </p>
            </div>
            <label className="relative inline-flex items-center cursor-pointer">
              <input
                type="checkbox"
                checked={value}
                onChange={(e) => setSettings({
                  ...settings,
                  notifications: { ...settings.notifications, [key]: e.target.checked }
                })}
                className="sr-only peer"
              />
              <div className="w-11 h-6 bg-gray-200 peer-focus:outline-none rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-gray-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-pokemon-blue"></div>
            </label>
          </div>
        ))}
      </div>

      <button
        onClick={() => handleSave('notifications')}
        className="btn-primary"
      >
        Guardar Preferencias de Notificaciones
      </button>
    </div>
  );

  const renderPrivacySettings = () => (
    <div className="space-y-6">
      <h3 className="text-lg font-semibold">Configuración de Privacidad</h3>
      
      <div className="space-y-4">
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-2">
            Visibilidad del Perfil
          </label>
          <select
            value={settings.privacy.profileVisibility}
            onChange={(e) => setSettings({
              ...settings,
              privacy: { ...settings.privacy, profileVisibility: e.target.value }
            })}
            className="input-field"
          >
            <option value="public">Público</option>
            <option value="friends">Solo Amigos</option>
            <option value="private">Privado</option>
          </select>
        </div>

        <div>
          <label className="block text-sm font-medium text-gray-700 mb-2">
            Historial de Intercambios
          </label>
          <select
            value={settings.privacy.tradeHistory}
            onChange={(e) => setSettings({
              ...settings,
              privacy: { ...settings.privacy, tradeHistory: e.target.value }
            })}
            className="input-field"
          >
            <option value="public">Público</option>
            <option value="friends">Solo Amigos</option>
            <option value="private">Privado</option>
          </select>
        </div>

        <div>
          <label className="block text-sm font-medium text-gray-700 mb-2">
            Lista de Amigos
          </label>
          <select
            value={settings.privacy.friendList}
            onChange={(e) => setSettings({
              ...settings,
              privacy: { ...settings.privacy, friendList: e.target.value }
            })}
            className="input-field"
          >
            <option value="public">Pública</option>
            <option value="friends">Solo Amigos</option>
            <option value="private">Privada</option>
          </select>
        </div>

        <div>
          <label className="block text-sm font-medium text-gray-700 mb-2">
            Estado en Línea
          </label>
          <select
            value={settings.privacy.onlineStatus}
            onChange={(e) => setSettings({
              ...settings,
              privacy: { ...settings.privacy, onlineStatus: e.target.value }
            })}
            className="input-field"
          >
            <option value="public">Público</option>
            <option value="friends">Solo Amigos</option>
            <option value="private">Privado</option>
          </select>
        </div>
      </div>

      <button
        onClick={() => handleSave('privacy')}
        className="btn-primary"
      >
        Guardar Configuración de Privacidad
      </button>
    </div>
  );

  const renderAppearanceSettings = () => (
    <div className="space-y-6">
      <h3 className="text-lg font-semibold">Apariencia</h3>
      
      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-2">
            Tema
          </label>
          <select
            value={settings.appearance.theme}
            onChange={(e) => setSettings({
              ...settings,
              appearance: { ...settings.appearance, theme: e.target.value }
            })}
            className="input-field"
          >
            <option value="light">Claro</option>
            <option value="dark">Oscuro</option>
            <option value="auto">Automático</option>
          </select>
        </div>

        <div>
          <label className="block text-sm font-medium text-gray-700 mb-2">
            Idioma
          </label>
          <select
            value={settings.appearance.language}
            onChange={(e) => setSettings({
              ...settings,
              appearance: { ...settings.appearance, language: e.target.value }
            })}
            className="input-field"
          >
            <option value="es">Español</option>
            <option value="en">English</option>
            <option value="fr">Français</option>
            <option value="de">Deutsch</option>
          </select>
        </div>
      </div>

      <div className="flex items-center justify-between p-4 border border-gray-200 rounded-lg">
        <div>
          <h4 className="font-medium text-gray-900">Modo Compacto</h4>
          <p className="text-sm text-gray-600">
            Mostrar más contenido en menos espacio
          </p>
        </div>
        <label className="relative inline-flex items-center cursor-pointer">
          <input
            type="checkbox"
            checked={settings.appearance.compactMode}
            onChange={(e) => setSettings({
              ...settings,
              appearance: { ...settings.appearance, compactMode: e.target.checked }
            })}
            className="sr-only peer"
          />
          <div className="w-11 h-6 bg-gray-200 peer-focus:outline-none rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-gray-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-pokemon-blue"></div>
        </label>
      </div>

      <button
        onClick={() => handleSave('appearance')}
        className="btn-primary"
      >
        Guardar Preferencias de Apariencia
      </button>
    </div>
  );

  const tabs = [
    { id: 'profile', name: 'Perfil', icon: FaUser },
    { id: 'notifications', name: 'Notificaciones', icon: FaBell },
    { id: 'privacy', name: 'Privacidad', icon: FaShield },
    { id: 'appearance', name: 'Apariencia', icon: FaPalette },
  ];

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="card">
        <h1 className="text-2xl font-bold text-gray-900">Configuración</h1>
        <p className="text-gray-600">
          Personaliza tu experiencia en PokéNetwork
        </p>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-4 gap-6">
        {/* Navegación */}
        <div className="lg:col-span-1">
          <div className="card space-y-2">
            {tabs.map((tab) => {
              const Icon = tab.icon;
              return (
                <button
                  key={tab.id}
                  onClick={() => setActiveTab(tab.id)}
                  className={`w-full flex items-center space-x-3 px-4 py-3 rounded-lg transition-colors ${
                    activeTab === tab.id
                      ? 'bg-pokemon-red text-white'
                      : 'text-gray-700 hover:bg-gray-100'
                  }`}
                >
                  <Icon className="h-5 w-5" />
                  <span className="font-medium">{tab.name}</span>
                </button>
              );
            })}
          </div>
        </div>

        {/* Contenido */}
        <div className="lg:col-span-3">
          <div className="card">
            {activeTab === 'profile' && renderProfileSettings()}
            {activeTab === 'notifications' && renderNotificationSettings()}
            {activeTab === 'privacy' && renderPrivacySettings()}
            {activeTab === 'appearance' && renderAppearanceSettings()}
          </div>
        </div>
      </div>
    </div>
  );
};

export default SettingsPage;