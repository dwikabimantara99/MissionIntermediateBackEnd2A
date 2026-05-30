function mapDatabaseError(error) {
  if (error.code === 'ER_DUP_ENTRY') {
    return {
      statusCode: 409,
      message: 'Data already exists. Check unique fields such as slug or email.'
    };
  }

  if (error.code === 'ER_NO_REFERENCED_ROW_2') {
    return {
      statusCode: 400,
      message: 'Referenced data was not found. Check category_id and tutor_id.'
    };
  }

  if (error.code === 'ER_ROW_IS_REFERENCED_2') {
    return {
      statusCode: 409,
      message: 'Data cannot be deleted because it is still used by another table.'
    };
  }

  return null;
}

export function notFoundHandler(req, res) {
  res.status(404).json({
    success: false,
    message: `Route ${req.method} ${req.originalUrl} not found`
  });
}

export function errorHandler(error, req, res, next) {
  const databaseError = mapDatabaseError(error);
  const statusCode = error.statusCode || databaseError?.statusCode || 500;
  const message = databaseError?.message || error.message || 'Internal server error';

  res.status(statusCode).json({
    success: false,
    message
  });
}
