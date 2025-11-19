import { useRouter } from 'next/router';
import UserProfile from '../../components/profile/UserProfile';

const ProfilePage = () => {
  const router = useRouter();
  const { username } = router.query;

  // Datos de ejemplo del usuario
  const userData = {
    username: username || 'AshKetchum',
    level: 25,
    pokemonCount: 85,
    tradesCompleted: 42,
    friendsCount: 67,
    reputation: 95,
    sightingsReported: 128,
    bio: 'Entrenador Pokémon apasionado por los Pokémon eléctricos. Siempre en busca de nuevas aventuras y amigos para intercambiar.',
    joinDate: '2023-06-15',
    team: 'Valor',
    region: 'Kanto',
    experience: 12500,
    nextLevelExp: 15000,
    levelProgress: 83,
    favoritePokemon: [
      { id: 25, name: 'pikachu' },
      { id: 6, name: 'charizard' },
      { id: 9, name: 'blastoise' }
    ],
    ranking: 1247,
    streakDays: 12
  };

  return (
    <div className="space-y-6">
      <UserProfile user={userData} isOwnProfile={username === 'current'} />
    </div>
  );
};

export default ProfilePage;