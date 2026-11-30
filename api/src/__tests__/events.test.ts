import request from 'supertest';
import { createApp } from '../app.js';
import { connectDatabase, disconnectDatabase } from '../config/database.js';
import mongoose from 'mongoose';
import { MongoMemoryServer } from 'mongodb-memory-server';

let mongod: MongoMemoryServer;
const app = createApp();

beforeAll(async () => {
  mongod = await MongoMemoryServer.create();
  await connectDatabase(mongod.getUri());
});

afterAll(async () => {
  await disconnectDatabase();
  await mongod.stop();
});

afterEach(async () => {
  const collections = mongoose.connection.collections;
  for (const key in collections) {
    await collections[key]!.deleteMany({});
  }
});

const organizerUser = {
  email: 'organizer@uni.edu',
  password: 'OrgPass123!',
  fullName: 'Club Organizer',
  role: 'organizer',
};

const attendeeUser = {
  email: 'attendee@uni.edu',
  password: 'AttPass123!',
  fullName: 'Test Attendee',
  role: 'attendee',
};

async function registerAndLogin(user: typeof organizerUser) {
  const res = await request(app).post('/api/v1/auth/register').send(user);
  return { accessToken: res.body.accessToken as string, userId: res.body.user._id as string };
}

async function createClub(accessToken: string) {
  const res = await request(app)
    .post('/api/v1/clubs')
    .set('Authorization', `Bearer ${accessToken}`)
    .send({
      name: 'Tech Club',
      description: 'Campus technology club',
      category: 'technology',
    });
  return res.body.club as { _id: string };
}

describe('Events API', () => {
  let organizerToken: string;
  let attendeeToken: string;
  let clubId: string;

  beforeEach(async () => {
    const org = await registerAndLogin(organizerUser);
    organizerToken = org.accessToken;
    const att = await registerAndLogin(attendeeUser);
    attendeeToken = att.accessToken;
    const club = await createClub(organizerToken);
    clubId = club._id;
  });

  describe('POST /api/v1/events', () => {
    it('should create an event as organizer', async () => {
      const res = await request(app)
        .post('/api/v1/events')
        .set('Authorization', `Bearer ${organizerToken}`)
        .send({
          clubId,
          title: 'Tech Conference 2026',
          description: 'Annual technology conference',
          venue: 'Main Auditorium',
          category: 'technology',
          startDate: new Date(Date.now() + 86400000).toISOString(),
          endDate: new Date(Date.now() + 90000000).toISOString(),
          capacity: 100,
        });

      expect(res.status).toBe(201);
      expect(res.body.event).toHaveProperty('_id');
      expect(res.body.event.title).toBe('Tech Conference 2026');
      expect(res.body.event.registeredCount).toBe(0);
    });

    it('should return 403 if attendee tries to create event', async () => {
      const res = await request(app)
        .post('/api/v1/events')
        .set('Authorization', `Bearer ${attendeeToken}`)
        .send({
          clubId,
          title: 'Unauthorized Event',
          description: 'Should fail',
          venue: 'Nowhere',
          category: 'social',
          startDate: new Date(Date.now() + 86400000).toISOString(),
          endDate: new Date(Date.now() + 90000000).toISOString(),
          capacity: 50,
        });

      expect(res.status).toBe(403);
    });
  });

  describe('GET /api/v1/events', () => {
    it('should list published events publicly', async () => {
      // Create an event first
      await request(app)
        .post('/api/v1/events')
        .set('Authorization', `Bearer ${organizerToken}`)
        .send({
          clubId,
          title: 'Public Event',
          description: 'Open to all',
          venue: 'Campus Hall',
          category: 'social',
          startDate: new Date(Date.now() + 86400000).toISOString(),
          endDate: new Date(Date.now() + 90000000).toISOString(),
          capacity: 200,
        });

      // Use category filter (not text search) so no $text index needed in MongoMemoryServer
      const res = await request(app).get('/api/v1/events?category=social');
      expect(res.status).toBe(200);
      expect(res.body).toHaveProperty('events');
      expect(Array.isArray(res.body.events)).toBe(true);
      expect(res.body.events.length).toBeGreaterThanOrEqual(1);
      expect(res.body).toHaveProperty('total');
      expect(res.body).toHaveProperty('page');
    });

    it('should support pagination parameters', async () => {
      const res = await request(app).get('/api/v1/events?page=1&limit=5');
      expect(res.status).toBe(200);
      expect(res.body).toHaveProperty('totalPages');
      expect(res.body.limit).toBeLessThanOrEqual(50);
    });
  });
});
