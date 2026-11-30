import crypto from 'crypto';
import { env } from '../config/env.js';

export interface TicketQRPayload {
  ticketId: string;
  ticketNumber: string;
  eventId: string;
  userId: string;
  timestamp: number;
}

export function signTicketData(payload: TicketQRPayload): string {
  const data = `${payload.ticketId}:${payload.ticketNumber}:${payload.eventId}:${payload.userId}:${payload.timestamp}`;
  return crypto.createHmac('sha256', env.TICKET_SIGN_SECRET).update(data).digest('hex');
}

export function generateSignedQRPayload(payload: TicketQRPayload): string {
  const signature = signTicketData(payload);
  const bundle = {
    ...payload,
    signature,
  };
  return Buffer.from(JSON.stringify(bundle)).toString('base64');
}

export function verifySignedQRPayload(qrBase64: string): TicketQRPayload & { isValid: boolean } {
  try {
    const raw = Buffer.from(qrBase64, 'base64').toString('utf-8');
    const parsed = JSON.parse(raw);
    const { signature, ...payload } = parsed;

    const expectedSignature = signTicketData(payload);
    const isValid = crypto.timingSafeEqual(
      Buffer.from(signature, 'hex'),
      Buffer.from(expectedSignature, 'hex')
    );

    return {
      ...payload,
      isValid,
    };
  } catch {
    return {
      ticketId: '',
      ticketNumber: '',
      eventId: '',
      userId: '',
      timestamp: 0,
      isValid: false,
    };
  }
}
