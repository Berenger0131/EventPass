// Test environment setup – runs before all test suites.
process.env['NODE_ENV'] = 'test';
process.env['MONGODB_URI'] = 'mongodb://localhost/test';
process.env['JWT_ACCESS_SECRET'] = 'test-access-secret-at-least-32chars-long';
process.env['JWT_REFRESH_SECRET'] = 'test-refresh-secret-at-least-32chars-long';
process.env['TICKET_SIGN_SECRET'] = 'test-ticket-secret-at-least-32chars-long';
process.env['JWT_ACCESS_EXPIRES_IN'] = '15m';
process.env['JWT_REFRESH_EXPIRES_IN'] = '7d';
process.env['PORT'] = '5000';
process.env['RATE_LIMIT_WINDOW_MS'] = '900000';
process.env['RATE_LIMIT_MAX'] = '100';
process.env['BODY_LIMIT'] = '1mb';
process.env['CORS_ORIGINS'] = '*';
