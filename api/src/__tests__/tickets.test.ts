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

async function registerAndLogin(user: { email: string; password: string; fullName: string; role: string }) {
  const res = await request(app).post('/api/v1/auth/register').send(user);
  return { accessToken: res.body.accessToken as string, userId: res.body.user._id as string };
}

async function createClubAndEvent(organizerToken: string) {
  const clubRes = await request(app)
    .post('/api/v1/clubs')
    .set('Authorization', `Bearer ${organizerToken}`)
    .send({ name: 'Science Club', description: 'Science events', category: 'academic' });
  const clubId = clubRes.body.club._id as string;

  const eventRes = await request(app)
    .post('/api/v1/events')
    .set('Authorization', `Bearer ${organizerToken}`)
    .send({
      clubId,
      title: 'Science Fair',
      description: 'Annual science fair',
      venue: 'Lab Building',
      category: 'academic',
      startDate: new Date(Date.now() + 86400000).toISOString(),
      endDate: new Date(Date.now() + 90000000).toISOString(),
      capacity: 50,
    });
  return { clubId, eventId: eventRes.body.event._id as string };
}

describe('Ticket Registration API', () => {
  let organizerToken: string;
  let attendeeToken: string;
  let attendee2Token: string;
  let eventId: string;

  beforeEach(async () => {
    const org = await registerAndLogin({ email: 'org@uni.edu', password: 'OrgPass123!', fullName: 'Organizer', role: 'organizer' });
    organizerToken = org.accessToken;
    const att = await registerAndLogin({ email: 'att@uni.edu', password: 'AttPass123!', fullName: 'Attendee', role: 'attendee' });
    attendeeToken = att.accessToken;
    const att2 = await registerAndLogin({ email: 'att2@uni.edu', password: 'AttPass123!', fullName: 'Attendee2', role: 'attendee' });
    attendee2Token = att2.accessToken;

    const { eventId: eid } = await createClubAndEvent(organizerToken);
    eventId = eid;
  });

  describe('POST /api/v1/events/:id/register', () => {
    it('should book a ticket for attendee', async () => {
      const res = await request(app)
        .post(`/api/v1/events/${eventId}/register`)
        .set('Authorization', `Bearer ${attendeeToken}`);

      expect(res.status).toBe(201);
      expect(res.body.ticket).toHaveProperty('_id');
      expect(res.body.ticket.status).toBe('issued');
      expect(res.body.ticket).toHaveProperty('qrPayload');
    });

    it('should prevent duplicate booking', async () => {
      await request(app)
        .post(`/api/v1/events/${eventId}/register`)
        .set('Authorization', `Bearer ${attendeeToken}`);

      const res = await request(app)
        .post(`/api/v1/events/${eventId}/register`)
        .set('Authorization', `Bearer ${attendeeToken}`);

      expect(res.status).toBe(409);
    });

    it('should return 401 without authentication', async () => {
      const res = await request(app).post(`/api/v1/events/${eventId}/register`);
      expect(res.status).toBe(401);
    });
  });

  describe('GET /api/v1/tickets/my', () => {
    it('should list attendee tickets', async () => {
      await request(app)
        .post(`/api/v1/events/${eventId}/register`)
        .set('Authorization', `Bearer ${attendeeToken}`);

      const res = await request(app)
        .get('/api/v1/tickets/my')
        .set('Authorization', `Bearer ${attendeeToken}`);

      expect(res.status).toBe(200);
      expect(res.body.tickets).toHaveLength(1);
      expect(res.body.tickets[0].status).toBe('issued');
    });
  });

  describe('DELETE /api/v1/tickets/:id (cancel)', () => {
    it('should cancel ticket and decrement registeredCount', async () => {
      const bookRes = await request(app)
        .post(`/api/v1/events/${eventId}/register`)
        .set('Authorization', `Bearer ${attendeeToken}`);
      const ticketId = bookRes.body.ticket._id as string;

      const cancelRes = await request(app)
        .delete(`/api/v1/tickets/${ticketId}`)
        .set('Authorization', `Bearer ${attendeeToken}`);

      expect(cancelRes.status).toBe(200);

      // Verify event count decremented
      const eventRes = await request(app).get(`/api/v1/events/${eventId}`);
      expect(eventRes.body.event.registeredCount).toBe(0);
    });
  });

  describe('Overbooking prevention', () => {
    it('should refuse booking when event is full', async () => {
      // Create event with capacity 1
      const clubRes = await request(app)
        .post('/api/v1/clubs')
        .set('Authorization', `Bearer ${organizerToken}`)
        .send({ name: 'Mini Club', description: 'Tiny club', category: 'social' });

      const eventRes = await request(app)
        .post('/api/v1/events')
        .set('Authorization', `Bearer ${organizerToken}`)
        .send({
          clubId: clubRes.body.club._id,
          title: 'Full Event',
          description: 'Only 1 spot',
          venue: 'Small Room',
          category: 'social',
          startDate: new Date(Date.now() + 86400000).toISOString(),
          endDate: new Date(Date.now() + 90000000).toISOString(),
          capacity: 1,
        });
      const fullEventId = eventRes.body.event._id as string;

      // First attendee books successfully
      await request(app)
        .post(`/api/v1/events/${fullEventId}/register`)
        .set('Authorization', `Bearer ${attendeeToken}`);

      // Second attendee should get 409
      const res = await request(app)
        .post(`/api/v1/events/${fullEventId}/register`)
        .set('Authorization', `Bearer ${attendee2Token}`);

      expect(res.status).toBe(409);
      expect(res.body.error.code).toBe('EVENT_FULL');
    });
  });
});
