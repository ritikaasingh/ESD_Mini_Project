import { useEffect, useState } from 'react';
import { api } from './api';
import LoginPage from './pages/LoginPage';
import TimetablePage from './pages/TimetablePage';

// Decides what to show: Login page (not logged in) or Timetable page (logged in).
export default function App() {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    api.getCurrentUser()
      .then(setUser)
      .catch((err) => {
        // 401 simply means "not logged in yet". Anything else is a real problem.
        if (err.status !== 401) setError('Cannot reach the server. Is the backend running?');
      })
      .finally(() => setLoading(false));
  }, []);

  async function handleLogout() {
    await api.logout();
    setUser(null);
  }

  if (loading) return <p className="center">Loading...</p>;
  if (!user) return <LoginPage serverError={error} />;

  const isAdmin = user.role === 'ADMIN';

  return (
    <>
      <header className="header">
        <h1>Academic ERP · Course Timetable</h1>
        <div className="user-info">
          {user.pictureUrl && <img src={user.pictureUrl} alt="" className="avatar" referrerPolicy="no-referrer" />}
          <span>{user.name}</span>
          <span className={isAdmin ? 'badge badge-admin' : 'badge'}>{user.role}</span>
          <button className="button-secondary" onClick={handleLogout}>Logout</button>
        </div>
      </header>
      <TimetablePage isAdmin={isAdmin} />
    </>
  );
}
