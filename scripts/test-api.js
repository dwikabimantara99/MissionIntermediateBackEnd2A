const baseUrl = process.env.TEST_BASE_URL || 'http://localhost:3000';

function assert(condition, message) {
  if (!condition) {
    throw new Error(message);
  }
}

async function request(path, options = {}) {
  const response = await fetch(`${baseUrl}${path}`, {
    headers: {
      'Content-Type': 'application/json',
      ...(options.headers || {})
    },
    ...options
  });

  const body = await response.json();

  return {
    status: response.status,
    body
  };
}

async function run() {
  const health = await request('/');
  assert(health.status === 200, 'GET / should return 200');
  assert(health.body.success === true, 'GET / should return success true');

  const listBefore = await request('/course');
  assert(listBefore.status === 200, 'GET /course should return 200');
  assert(Array.isArray(listBefore.body.data), 'GET /course data should be an array');
  assert(listBefore.body.data.length > 0, 'GET /course should return seeded course data');

  const detail = await request('/course/1');
  assert(detail.status === 200, 'GET /course/1 should return 200');
  assert(detail.body.data.id === 1, 'GET /course/1 should return course id 1');

  const timestamp = Date.now();
  const createPayload = {
    category_id: 1,
    tutor_id: 1,
    title: `API Testing Course ${timestamp}`,
    slug: `api-testing-course-${timestamp}`,
    description: 'Course sementara untuk verifikasi otomatis CRUD API.',
    price: 99000,
    level: 'beginner',
    thumbnail_url: 'https://example.com/images/api-testing.jpg',
    status: 'published'
  };

  const created = await request('/course', {
    method: 'POST',
    body: JSON.stringify(createPayload)
  });
  assert(created.status === 201, 'POST /course should return 201');
  assert(created.body.data.id, 'POST /course should return created course id');

  const createdId = created.body.data.id;

  const updated = await request(`/course/${createdId}`, {
    method: 'PATCH',
    body: JSON.stringify({
      title: `API Testing Course Updated ${timestamp}`,
      price: 129000
    })
  });
  assert(updated.status === 200, 'PATCH /course/:id should return 200');
  assert(updated.body.data.price === 129000, 'PATCH /course/:id should update course price');

  const deleted = await request(`/course/${createdId}`, {
    method: 'DELETE'
  });
  assert(deleted.status === 200, 'DELETE /course/:id should return 200');
  assert(deleted.body.success === true, 'DELETE /course/:id should return success true');

  const deletedDetail = await request(`/course/${createdId}`);
  assert(deletedDetail.status === 404, 'Deleted course should return 404');

  console.log('All API checks passed');
}

run().catch((error) => {
  console.error(error.message);
  process.exit(1);
});
