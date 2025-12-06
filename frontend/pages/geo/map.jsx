// pages/geo/map.jsx
import { useState, useEffect } from 'react';
import { geoAPI } from '../../utils/api';
import { useRouter } from 'next/router';

const MapPage = () => {
  const router = useRouter();
  const { event } = router.query;

  const [heatmap, setHeatmap] = useState([]);

  useEffect(() => {
    loadHeatmap();
  }, []);

  const loadHeatmap = async () => {
    const res = await geoAPI.getHeatmap();
    setHeatmap(res.data.data);
  };

  return (
    <div className="card">
      <h1 className="text-xl font-bold">Mapa Pokémon</h1>
      <p>Avistamientos recientes</p>

      <pre className="bg-gray-200 mt-4 p-4 rounded-lg max-h-64 overflow-auto">
        {JSON.stringify(heatmap, null, 2)}
      </pre>

      {event && (
        <div className="mt-4">
          <strong>Evento seleccionado:</strong> {event}
        </div>
      )}
    </div>
  );
};

export default MapPage;
