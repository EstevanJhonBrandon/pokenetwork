import { useState, useRef, useEffect } from 'react';
import { FaPaperPlane, FaEllipsisV } from 'react-icons/fa';

const Chat = ({ isOpen, onClose }) => {
  const [messages, setMessages] = useState([
    { id: 1, user: 'AshKetchum', content: '¡Hola! ¿Tienes algún Pikachu para intercambiar?', time: '10:30 AM', isOwn: false },
    { id: 2, user: 'Yo', content: '¡Hola Ash! Sí, tengo uno con voltio cruel.', time: '10:31 AM', isOwn: true },
    { id: 3, user: 'AshKetchum', content: '¡Perfecto! ¿Te interesaría por mi Charmander?', time: '10:32 AM', isOwn: false },
  ]);
  const [newMessage, setNewMessage] = useState('');
  const messagesEndRef = useRef(null);

  const scrollToBottom = () => {
    messagesEndRef.current?.scrollIntoView({ behavior: "smooth" });
  };

  useEffect(() => {
    scrollToBottom();
  }, [messages]);

  const handleSendMessage = (e) => {
    e.preventDefault();
    if (newMessage.trim()) {
      const message = {
        id: messages.length + 1,
        user: 'Yo',
        content: newMessage,
        time: new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }),
        isOwn: true
      };
      setMessages([...messages, message]);
      setNewMessage('');
    }
  };

  if (!isOpen) return null;

  return (
    <div className="fixed bottom-4 right-4 w-80 bg-white rounded-xl shadow-xl border border-gray-200 flex flex-col max-h-96">
      {/* Header del Chat */}
      <div className="flex items-center justify-between p-4 border-b border-gray-200 bg-pokemon-blue text-white rounded-t-xl">
        <div className="flex items-center space-x-3">
          <div className="h-8 w-8 bg-white rounded-full flex items-center justify-center">
            <span className="text-pokemon-blue font-medium text-sm">A</span>
          </div>
          <div>
            <h4 className="font-semibold">AshKetchum</h4>
            <p className="text-xs opacity-80">En línea</p>
          </div>
        </div>
        <div className="flex items-center space-x-2">
          <button className="text-white hover:text-gray-200">
            <FaEllipsisV />
          </button>
          <button 
            onClick={onClose}
            className="text-white hover:text-gray-200 text-lg font-bold"
          >
            ×
          </button>
        </div>
      </div>

      {/* Mensajes */}
      <div className="flex-1 overflow-y-auto p-4 space-y-3">
        {messages.map((message) => (
          <div
            key={message.id}
            className={`flex ${message.isOwn ? 'justify-end' : 'justify-start'}`}
          >
            <div
              className={`max-w-xs lg:max-w-md px-4 py-2 rounded-2xl ${
                message.isOwn
                  ? 'bg-pokemon-blue text-white rounded-br-none'
                  : 'bg-gray-100 text-gray-800 rounded-bl-none'
              }`}
            >
              {!message.isOwn && (
                <div className="text-xs font-medium opacity-80">{message.user}</div>
              )}
              <p className="text-sm">{message.content}</p>
              <div className={`text-xs mt-1 ${message.isOwn ? 'text-blue-100' : 'text-gray-500'}`}>
                {message.time}
              </div>
            </div>
          </div>
        ))}
        <div ref={messagesEndRef} />
      </div>

      {/* Input de Mensaje */}
      <form onSubmit={handleSendMessage} className="p-4 border-t border-gray-200">
        <div className="flex space-x-2">
          <input
            type="text"
            value={newMessage}
            onChange={(e) => setNewMessage(e.target.value)}
            placeholder="Escribe un mensaje..."
            className="input-field flex-1 text-sm"
          />
          <button
            type="submit"
            className="btn-primary p-2"
            disabled={!newMessage.trim()}
          >
            <FaPaperPlane className="h-4 w-4" />
          </button>
        </div>
      </form>
    </div>
  );
};

export default Chat;