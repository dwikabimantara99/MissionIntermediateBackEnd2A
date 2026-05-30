import express from 'express';
import { errorHandler, notFoundHandler } from './middlewares/error.middleware.js';
import courseRoutes from './routes/course.routes.js';

const app = express();

app.use(express.json());

app.get('/', (req, res) => {
  res.status(200).json({
    success: true,
    message: 'Edu Course API is running',
    endpoints: {
      courses: '/course'
    }
  });
});

app.use('/course', courseRoutes);

app.use(notFoundHandler);
app.use(errorHandler);

export default app;
