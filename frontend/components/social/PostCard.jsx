import { useState } from 'react';
import { FaHeart, FaComment, FaShare, FaEllipsisH } from 'react-icons/fa';

const PostCard = ({ post }) => {
  const [isLiked, setIsLiked] = useState(post.isLiked);
  const [likesCount, setLikesCount] = useState(post.likesCount);
  const [showComments, setShowComments] = useState(false);

  const handleLike = async () => {
    try {
      // Aquí iría la llamada a la API
      setIsLiked(!isLiked);
      setLikesCount(isLiked ? likesCount - 1 : likesCount + 1);
    } catch (error) {
      console.error('Error al dar like:', error);
    }
  };

  return (
    <div className="card mb-4">
      {/* Header del Post */}
      <div className="flex items-center justify-between mb-3">
        <div className="flex items-center space-x-3">
          <div className="h-10 w-10 bg-pokemon-blue rounded-full flex items-center justify-center">
            <span className="text-white font-medium text-sm">
              {post.user.username.charAt(0)}
            </span>
          </div>
          <div>
            <h4 className="font-semibold text-gray-900">{post.user.username}</h4>
            <p className="text-xs text-gray-500">
              {new Date(post.createdAt).toLocaleDateString()} • 
              {post.location && ` 📍 ${post.location}`}
            </p>
          </div>
        </div>
        <button className="text-gray-400 hover:text-gray-600">
          <FaEllipsisH />
        </button>
      </div>

      {/* Contenido del Post */}
      <div className="mb-3">
        <p className="text-gray-700 whitespace-pre-line">{post.content}</p>
        {post.image && (
          <img 
            src={post.image} 
            alt="Post content" 
            className="mt-3 rounded-lg w-full max-h-96 object-cover"
          />
        )}
      </div>

      {/* Estadísticas */}
      <div className="flex items-center justify-between text-sm text-gray-500 mb-3">
        <div className="flex items-center space-x-4">
          <span>{likesCount} me gusta</span>
          <span>{post.commentsCount} comentarios</span>
        </div>
      </div>

      {/* Acciones */}
      <div className="flex border-t border-gray-100 pt-3">
        <button
          onClick={handleLike}
          className={`flex-1 flex items-center justify-center py-2 rounded-lg transition-colors ${
            isLiked 
              ? 'text-pokemon-red bg-red-50' 
              : 'text-gray-500 hover:text-pokemon-red hover:bg-red-50'
          }`}
        >
          <FaHeart className={`mr-2 ${isLiked ? 'fill-current' : ''}`} />
          Me gusta
        </button>
        
        <button
          onClick={() => setShowComments(!showComments)}
          className="flex-1 flex items-center justify-center py-2 text-gray-500 hover:text-pokemon-blue hover:bg-blue-50 rounded-lg transition-colors"
        >
          <FaComment className="mr-2" />
          Comentar
        </button>
        
        <button className="flex-1 flex items-center justify-center py-2 text-gray-500 hover:text-pokemon-green hover:bg-green-50 rounded-lg transition-colors">
          <FaShare className="mr-2" />
          Compartir
        </button>
      </div>

      {/* Comentarios */}
      {showComments && (
        <div className="mt-3 border-t border-gray-100 pt-3">
          <div className="flex space-x-3 mb-3">
            <input
              type="text"
              placeholder="Escribe un comentario..."
              className="input-field flex-1 text-sm"
            />
            <button className="btn-primary text-sm px-3">
              Publicar
            </button>
          </div>
          
          {/* Lista de comentarios */}
          {post.comments?.map((comment) => (
            <div key={comment.id} className="flex space-x-3 py-2">
              <div className="h-8 w-8 bg-pokemon-green rounded-full flex items-center justify-center flex-shrink-0">
                <span className="text-white text-xs font-medium">
                  {comment.user.username.charAt(0)}
                </span>
              </div>
              <div className="flex-1">
                <div className="bg-gray-50 rounded-lg p-3">
                  <div className="flex justify-between items-start">
                    <span className="font-medium text-sm">{comment.user.username}</span>
                    <span className="text-xs text-gray-400">
                      {new Date(comment.createdAt).toLocaleTimeString()}
                    </span>
                  </div>
                  <p className="text-sm text-gray-700 mt-1">{comment.content}</p>
                </div>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
};

export default PostCard;