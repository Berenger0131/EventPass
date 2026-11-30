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

const testUser = {
  email: 'test@student.edu',
  password: 'SecurePass123!',
  fullName: 'Test Student',
  role: 'attendee',
};

describe('POST /api/v1/auth/register', () => {
  it('should register a new user and return tokens', async () => {
    const res = await request(app).post('/api/v1/auth/register').send(testUser);
    expect(res.status).toBe(201);
    expect(res.body).toHaveProperty('accessToken');
    expect(res.body).toHaveProperty('refreshToken');
    expect(res.body.user.email).toBe(testUser.email);
    expect(res.body.user).not.toHaveProperty('passwordHash');
  });

  it('should return 409 if email already exists', async () => {
    await request(app).post('/api/v1/auth/register').send(testUser);
    const res = await request(app).post('/api/v1/auth/register').send(testUser);
    expect(res.status).toBe(409);
    expect(res.body.error.code).toBe('CONFLICT');
  });

  it('should return 422 for invalid email format', async () => {
    const res = await request(app).post('/api/v1/auth/register').send({ ...testUser, email: 'not-an-email' });
    expect(res.status).toBe(422);
  });
});

describe('POST /api/v1/auth/login', () => {
  beforeEach(async () => {
    await request(app).post('/api/v1/auth/register').send(testUser);
  });

  it('should login and return tokens', async () => {
    const res = await request(app).post('/api/v1/auth/login').send({ email: testUser.email, password: testUser.password });
    expect(res.status).toBe(200);
    expect(res.body).toHaveProperty('accessToken');
    expect(res.body).toHaveProperty('refreshToken');
  });

  it('should return 401 for wrong password', async () => {
    const res = await request(app).post('/api/v1/auth/login').send({ email: testUser.email, password: 'WrongPassword!' });
    expect(res.status).toBe(401);
  });
});

describe('POST /api/v1/auth/refresh', () => {
  it('should rotate refresh token', async () => {
    const reg = await request(app).post('/api/v1/auth/register').send(testUser);
    const { refreshToken } = reg.body;

    const res = await request(app).post('/api/v1/auth/refresh').send({ refreshToken });
    expect(res.status).toBe(200);
    expect(res.body).toHaveProperty('accessToken');
    expect(res.body.refreshToken).not.toBe(refreshToken);
  });
});

describe('GET /api/v1/auth/me', () => {
  it('should return current user profile', async () => {
    const reg = await request(app).post('/api/v1/auth/register').send(testUser);
    const { accessToken } = reg.body;

    const res = await request(app).get('/api/v1/auth/me').set('Authorization', `Bearer ${accessToken}`);
    expect(res.status).toBe(200);
    expect(res.body.user.email).toBe(testUser.email);
  });

  it('should return 401 without token', async () => {
    const res = await request(app).get('/api/v1/auth/me');
    expect(res.status).toBe(401);
  });
});

describe('POST /api/v1/auth/google', () => {
  it('should sign in or register with Google credentials', async () => {
    const res = await request(app).post('/api/v1/auth/google').send({
      email: 'googleuser@student.edu',
      fullName: 'Google User',
      googleId: 'g-123456789',
    });
    expect(res.status).toBe(200);
    expect(res.body).toHaveProperty('accessToken');
    expect(res.body.user.email).toBe('googleuser@student.edu');
    expect(res.body.user.isEmailVerified).toBe(true);
  });
});

describe('Password recovery & Profile management', () => {
  it('should request forgot-password token and reset password', async () => {
    await request(app).post('/api/v1/auth/register').send(testUser);

    const forgotRes = await request(app).post('/api/v1/auth/forgot-password').send({
      email: testUser.email,
    });
    expect(forgotRes.status).toBe(200);
    expect(forgotRes.body).toHaveProperty('resetToken');

    const resetToken = forgotRes.body.resetToken;
    const resetRes = await request(app).post('/api/v1/auth/reset-password').send({
      token: resetToken,
      newPassword: 'BrandNewPass123!',
    });
    expect(resetRes.status).toBe(200);

    // Verify login with new password
    const loginRes = await request(app).post('/api/v1/auth/login').send({
      email: testUser.email,
      password: 'BrandNewPass123!',
    });
    expect(loginRes.status).toBe(200);
  });

  it('should update profile and phone number', async () => {
    const reg = await request(app).post('/api/v1/auth/register').send(testUser);
    const { accessToken } = reg.body;

    const updateRes = await request(app)
      .put('/api/v1/auth/profile')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({
        firstName: 'Jean',
        lastName: 'Dupont',
        phoneNumber: '+22670123456',
      });

    expect(updateRes.status).toBe(200);
    expect(updateRes.body.user.phoneNumber).toBe('+22670123456');
    expect(updateRes.body.user.fullName).toBe('Jean Dupont');
  });
});
