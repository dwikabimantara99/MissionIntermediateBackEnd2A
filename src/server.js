import app from './app.js';
import { testDatabaseConnection } from './config/database.js';

const PORT = Number(process.env.APP_PORT || 3000);

async function startServer() {
  try {
    await testDatabaseConnection();

    app.listen(PORT, () => {
      console.log(`Edu Course API is running on http://localhost:${PORT}`);
    });
  } catch (error) {
    console.error('Failed to connect to MySQL database.');

    if (Array.isArray(error.errors)) {
      error.errors.forEach((connectionError) => {
        console.error(connectionError.message || connectionError.code || connectionError);
      });
    } else {
      console.error(error.message || error.code || error);
    }

    process.exit(1);
  }
}

startServer();
