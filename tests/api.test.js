const request = require('supertest');
const app = require('../server');

describe('Clients API', () => {
  describe('GET /health', () => {
    it('should return health status', async () => {
      const response = await request(app)
        .get('/health')
        .expect(200);

      expect(response.body.status).toBe('healthy');
      expect(response.body.timestamp).toBeDefined();
      expect(response.body.uptime).toBeDefined();
    });
  });

  describe('GET /ready', () => {
    it('should return ready status', async () => {
      const response = await request(app)
        .get('/ready')
        .expect(200);

      expect(response.body.status).toBe('ready');
    });
  });

  describe('GET /api/clients', () => {
    it('should return empty array initially', async () => {
      const response = await request(app)
        .get('/api/clients')
        .expect(200);

      expect(Array.isArray(response.body)).toBe(true);
    });
  });

  describe('POST /api/clients', () => {
    it('should create a new client', async () => {
      const clientData = {
        name: 'John Doe',
        email: 'john@example.com',
        phone: '+1234567890',
        company: 'Test Company'
      };

      const response = await request(app)
        .post('/api/clients')
        .send(clientData)
        .expect(201);

      expect(response.body.name).toBe(clientData.name);
      expect(response.body.email).toBe(clientData.email);
      expect(response.body._id).toBeDefined();
    });

    it('should return 400 for invalid data', async () => {
      const invalidData = {
        name: 'John Doe'
        // Missing required email field
      };

      await request(app)
        .post('/api/clients')
        .send(invalidData)
        .expect(400);
    });
  });
});
