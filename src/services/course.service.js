import { pool } from '../config/database.js';

const LEVELS = ['beginner', 'intermediate', 'advanced'];
const STATUSES = ['draft', 'published', 'archived'];

const COURSE_FIELDS = `
  c.id,
  c.category_id,
  cat.name AS category_name,
  c.tutor_id,
  t.full_name AS tutor_name,
  c.title,
  c.slug,
  c.description,
  c.price,
  c.level,
  c.thumbnail_url,
  c.status,
  c.published_at,
  c.created_at
`;

const COURSE_JOIN = `
  FROM courses c
  JOIN categories cat ON cat.id = c.category_id
  JOIN tutors t ON t.id = c.tutor_id
`;

const CREATE_FIELDS = [
  'category_id',
  'tutor_id',
  'title',
  'slug',
  'description',
  'price',
  'level',
  'thumbnail_url',
  'status',
  'published_at'
];

const UPDATE_FIELDS = [
  'category_id',
  'tutor_id',
  'title',
  'slug',
  'description',
  'price',
  'level',
  'thumbnail_url',
  'status',
  'published_at'
];

function createHttpError(statusCode, message) {
  const error = new Error(message);
  error.statusCode = statusCode;
  return error;
}

function toPositiveInteger(value, fieldName) {
  const numberValue = Number(value);

  if (!Number.isInteger(numberValue) || numberValue <= 0) {
    throw createHttpError(400, `${fieldName} must be a positive integer`);
  }

  return numberValue;
}

function validateEnum(value, fieldName, allowedValues) {
  if (value !== undefined && value !== null && !allowedValues.includes(value)) {
    throw createHttpError(400, `${fieldName} must be one of: ${allowedValues.join(', ')}`);
  }
}

function validateCoursePayload(payload, { partial = false } = {}) {
  if (!payload || typeof payload !== 'object' || Array.isArray(payload)) {
    throw createHttpError(400, 'Request body must be a JSON object');
  }

  if (!partial) {
    const requiredFields = ['category_id', 'tutor_id', 'title', 'slug'];
    const missingFields = requiredFields.filter((field) => payload[field] === undefined || payload[field] === '');

    if (missingFields.length > 0) {
      throw createHttpError(400, `Missing required field(s): ${missingFields.join(', ')}`);
    }
  }

  if (payload.category_id !== undefined) {
    payload.category_id = toPositiveInteger(payload.category_id, 'category_id');
  }

  if (payload.tutor_id !== undefined) {
    payload.tutor_id = toPositiveInteger(payload.tutor_id, 'tutor_id');
  }

  if (payload.price !== undefined) {
    const price = Number(payload.price);

    if (Number.isNaN(price) || price < 0) {
      throw createHttpError(400, 'price must be a number greater than or equal to 0');
    }

    payload.price = price;
  }

  validateEnum(payload.level, 'level', LEVELS);
  validateEnum(payload.status, 'status', STATUSES);
}

export async function getAllCourses(filters = {}) {
  const conditions = [];
  const params = [];

  if (filters.status) {
    validateEnum(filters.status, 'status', STATUSES);
    conditions.push('c.status = ?');
    params.push(filters.status);
  }

  if (filters.level) {
    validateEnum(filters.level, 'level', LEVELS);
    conditions.push('c.level = ?');
    params.push(filters.level);
  }

  if (filters.category_id) {
    conditions.push('c.category_id = ?');
    params.push(toPositiveInteger(filters.category_id, 'category_id'));
  }

  if (filters.search) {
    conditions.push('(c.title LIKE ? OR c.slug LIKE ?)');
    params.push(`%${filters.search}%`, `%${filters.search}%`);
  }

  const whereClause = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';
  const [rows] = await pool.query(
    `SELECT ${COURSE_FIELDS} ${COURSE_JOIN} ${whereClause} ORDER BY c.id DESC`,
    params
  );

  return rows;
}

export async function getCourseById(id) {
  const [rows] = await pool.query(
    `SELECT ${COURSE_FIELDS} ${COURSE_JOIN} WHERE c.id = ? LIMIT 1`,
    [toPositiveInteger(id, 'id')]
  );

  return rows[0] || null;
}

export async function createCourse(payload) {
  validateCoursePayload(payload);

  const fields = CREATE_FIELDS.filter((field) => payload[field] !== undefined);
  const placeholders = fields.map(() => '?').join(', ');
  const values = fields.map((field) => payload[field]);

  const [result] = await pool.query(
    `INSERT INTO courses (${fields.join(', ')}) VALUES (${placeholders})`,
    values
  );

  return getCourseById(result.insertId);
}

export async function updateCourse(id, payload) {
  validateCoursePayload(payload, { partial: true });

  const fields = UPDATE_FIELDS.filter((field) => payload[field] !== undefined);

  if (fields.length === 0) {
    throw createHttpError(400, `Request body must include at least one editable field: ${UPDATE_FIELDS.join(', ')}`);
  }

  const assignments = fields.map((field) => `${field} = ?`).join(', ');
  const values = fields.map((field) => payload[field]);

  const [result] = await pool.query(
    `UPDATE courses SET ${assignments} WHERE id = ?`,
    [...values, toPositiveInteger(id, 'id')]
  );

  if (result.affectedRows === 0) {
    return null;
  }

  return getCourseById(id);
}

export async function deleteCourse(id) {
  const [result] = await pool.query('DELETE FROM courses WHERE id = ?', [toPositiveInteger(id, 'id')]);

  return result.affectedRows > 0;
}
