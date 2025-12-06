// pages/geo/nearby.jsx
import { useState, useEffect } from 'react';
import { geoAPI } from '../../utils/api';

const NearbyPage = () => {
  const [data, setData] = useState({ sightings: [], events: [] });
  const [userLocation, setUserLocation] = useState(null);

  useEffect(() => {
    navigator.geolocation.getCurrentPosition(async (pos) => {
      const lat = pos.coords.latitude;
      const lng = pos.coords.longitude;
      setUserLocation({ lat, lng });

      const res = await geoAPI.getNearby(lat, lng, 5);
      setData(res.data.data);
    });
  }, []);

  return (
    <div className="space-y-6">
      <div className="card">
        <h1 className="text-2xl font-bold">Cerca de ti</h1>
        {userLocation && (
          <p className="text-sm">
            📍 {userLocation.lat.toFixed(4)}, {userLocation.lng.toFixed(4)}
          </p>
        )}
      </div>

      <div className="card">
        <h3>Sightings recientes</h3>
        <pre className="max-h-64 overflow-auto bg-gray-200 p-4 rounded">
          {JSON.stringify(data.sightings, null, 2)}
        </pre>
      </div>

      <div className="card">
        <h3>Eventos cercanos</h3>
        <pre className="max-h-64 overflow-auto bg-gray-200 p-4 rounded">
          {JSON.stringify(data.events, null, 2)}
        </pre>
      </div>
    </div>
  );
};

export default NearbyPage;
