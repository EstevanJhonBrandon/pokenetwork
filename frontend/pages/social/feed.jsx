import { useState, useEffect } from 'react';
import PostCard from '../../components/social/PostCard';
import { socialAPI } from '../../utils/api';

const SocialFeed = () => {
  const [posts, setPosts] = useState([]);
  const [newPost, setNewPost] = useState('');
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    loadPosts();
  }, []);

  const loadPosts = async () => {
    try {
      // En una implementación real, esto vendría de la API
      const mockPosts = [
        {
          id: 1,
          user: { username: 'AshKetchum' },
          content: '¡Acabo de capturar un Pikachu salvaje en el Parque Central! ⚡ Fue una batalla épica, casi me gana con su voltio cruel. #Pikachu #Electrico',
          image: null,
          likesCount: 24,
          commentsCount: 8,
          isLiked: false,
          location: 'Parque Central',
          createdAt: new Date(Date.now() - 2 * 60 * 60 * 1000),
          comments: [
            { id: 1, user: { username: 'MistyWater' }, content: '¡Felicidades Ash! Siempre supiste que encontrarías uno.', createdAt: new Date(Date.now() - 1 * 60 * 60 * 1000) },
            { id: 2, user: { username: 'BrockRock' }, content: '¿Ya probaste sus movimientos? Debería tener un buen ataque especial.', createdAt: new Date(Date.now() - 30 * 60 * 1000) }
          ]
        },
        {
          id: 2,
          user: { username: 'MistyWater' },
          content: 'Organizando un encuentro de intercambios este sábado en el Centro Pokémon. Traigan sus Pokémon para intercambiar y hacer nuevos amigos! 🎉',
          image: null,
          likesCount: 42,
          commentsCount: 15,
          isLiked: true,
          location: 'Centro Pokémon',
          createdAt: new Date(Date.now() - 4 * 60 * 60 * 1000),
          comments: []
        }
      ];
      setPosts(mockPosts);
    } catch (error) {
      console.error('Error cargando posts:', error);
    } finally {
      setIsLoading(false);
    }
  };

  const handleCreatePost = async (e) => {
    e.preventDefault();
    if (!newPost.trim()) return;

    try {
      // En una implementación real, esto enviaría a la API
      const post = {
        id: posts.length + 1,
        user: { username: 'Yo' },
        content: newPost,
        image: null,
        likesCount: 0,
        commentsCount: 0,
        isLiked: false,
        location: 'Mi Ubicación',
        createdAt: new Date(),
        comments: []
      };
      
      setPosts([post, ...posts]);
      setNewPost('');
    } catch (error) {
      console.error('Error creando post:', error);
    }
  };

  if (isLoading) {
    return (
      <div className="space-y-6">
        {[1, 2, 3].map((n) => (
          <div key={n} className="card animate-pulse">
            <div className="flex space-x-3">
              <div className="h-10 w-10 bg-gray-300 rounded-full"></div>
              <div className="flex-1 space-y-2">
                <div className="h-4 bg-gray-300 rounded w-1/4"></div>
                <div className="h-3 bg-gray-300 rounded w-1/6"></div>
              </div>
            </div>
            <div className="mt-3 space-y-2">
              <div className="h-4 bg-gray-300 rounded"></div>
              <div className="h-4 bg-gray-300 rounded w-5/6"></div>
            </div>
          </div>
        ))}
      </div>
    );
  }

  return (
    <div className="space-y-6">
      {/* Crear Post */}
      <div className="card">
        <form onSubmit={handleCreatePost}>
          <textarea
            value={newPost}
            onChange={(e) => setNewPost(e.target.value)}
            placeholder="¿Qué está pasando en tu aventura Pokémon?"
            className="input-field h-24 resize-none"
            maxLength={500}
          />
          <div className="flex items-center justify-between mt-3">
            <div className="text-sm text-gray-500">
              {newPost.length}/500 caracteres
            </div>
            <button
              type="submit"
              disabled={!newPost.trim()}
              className="btn-primary disabled:bg-gray-400 disabled:cursor-not-allowed"
            >
              Publicar
            </button>
          </div>
        </form>
      </div>

      {/* Feed de Posts */}
      <div className="space-y-4">
        {posts.map((post) => (
          <PostCard key={post.id} post={post} />
        ))}
      </div>

      {/* Estado Vacío */}
      {posts.length === 0 && (
        <div className="text-center py-12">
          <div className="text-gray-400 text-6xl mb-4">📝</div>
          <h3 className="text-lg font-medium text-gray-900 mb-2">
            No hay publicaciones todavía
          </h3>
          <p className="text-gray-500 mb-4">
            Sé el primero en compartir tu aventura Pokémon con la comunidad.
          </p>
        </div>
      )}
    </div>
  );
};

export default SocialFeed;