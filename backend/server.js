require('dotenv').config();
const app = require('./src/app');

const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`[StudySpot] Backend API server running on port ${PORT}`);
  console.log(`[StudySpot] Supabase DB pooler: ${process.env.DATABASE_URL ? 'Configured' : 'Missing'}`);
});
