import StudioNav from './components/StudioNav';
import StudioHomePage from './pages/StudioHomePage';

export default function App() {
  return (
    <main style={{ fontFamily: 'sans-serif', padding: '2rem', maxWidth: '960px', margin: '0 auto' }}>
      <StudioNav />
      <h1>NIBLAN Creator Studio</h1>
      <StudioHomePage />
    </main>
  );
}
