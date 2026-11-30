/**
 * EventPass Demo Seed Script
 * Run: npx ts-node --esm src/seed.ts
 * Or via: npm run seed
 */
import dotenv from 'dotenv';
dotenv.config();

import mongoose from 'mongoose';
import bcrypt from 'bcryptjs';
import { User } from './modules/users/user.model.js';
import { Club } from './modules/clubs/club.model.js';
import { Event } from './modules/events/event.model.js';
import { Ticket } from './modules/tickets/ticket.model.js';
import { generateSignedQRPayload, signTicketData } from './utils/crypto.js';

const MONGODB_URI = process.env['MONGODB_URI'] ?? 'mongodb://localhost:27017/eventpass';

function generateTicketNumber(): string {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  let code = 'EP-';
  for (let i = 0; i < 8; i++) {
    code += chars[Math.floor(Math.random() * chars.length)];
  }
  return code;
}

async function seed() {
  console.log('🌱 Connecting to MongoDB...');
  await mongoose.connect(MONGODB_URI);
  console.log('✅ Connected\n');

  // Clear existing data
  await Promise.all([
    User.deleteMany({}),
    Club.deleteMany({}),
    Event.deleteMany({}),
    Ticket.deleteMany({}),
  ]);
  console.log('🗑️  Cleared existing data\n');

  const salt = await bcrypt.genSalt(12);

  // ─── Create Users ───────────────────────────────────────────────────────────
  const [admin, organizer1, organizer2, doorStaff, ...attendees] = await User.insertMany([
    {
      email: 'admin@eventpass.app',
      passwordHash: await bcrypt.hash('Admin@1234!', salt),
      fullName: 'Dr. Joseph Ouédraogo',
      firstName: 'Joseph',
      lastName: 'Ouédraogo',
      phoneNumber: '+22670112233',
      phoneVerified: true,
      isEmailVerified: true,
      role: 'admin',
      avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200&q=80',
      refreshTokens: [],
    },
    {
      email: 'organizer1@uni.edu',
      passwordHash: await bcrypt.hash('Org@1234!', salt),
      fullName: 'Marie Dubois',
      firstName: 'Marie',
      lastName: 'Dubois',
      phoneNumber: '+22676445566',
      phoneVerified: true,
      isEmailVerified: true,
      role: 'organizer',
      studentId: 'ORG-001',
      avatarUrl: 'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=200&q=80',
      refreshTokens: [],
    },
    {
      email: 'organizer2@uni.edu',
      passwordHash: await bcrypt.hash('Org@1234!', salt),
      fullName: 'Jean Martin',
      firstName: 'Jean',
      lastName: 'Martin',
      phoneNumber: '+22678990011',
      phoneVerified: true,
      isEmailVerified: true,
      role: 'organizer',
      studentId: 'ORG-002',
      avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&q=80',
      refreshTokens: [],
    },
    {
      email: 'doorstaff@uni.edu',
      passwordHash: await bcrypt.hash('Door@1234!', salt),
      fullName: 'Pierre Lefebvre',
      firstName: 'Pierre',
      lastName: 'Lefebvre',
      phoneNumber: '+22671223344',
      phoneVerified: true,
      isEmailVerified: true,
      role: 'door_staff',
      studentId: 'DS-001',
      avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&q=80',
      refreshTokens: [],
    },
    {
      email: 'alice@student.edu',
      passwordHash: await bcrypt.hash('Alice@1234!', salt),
      fullName: 'Alice Bernard',
      firstName: 'Alice',
      lastName: 'Bernard',
      phoneNumber: '+22675667788',
      phoneVerified: true,
      isEmailVerified: true,
      role: 'attendee',
      studentId: 'STU-001',
      avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200&q=80',
      refreshTokens: [],
    },
    {
      email: 'bob@student.edu',
      passwordHash: await bcrypt.hash('Bob@1234!', salt),
      fullName: 'Bob Moreau',
      firstName: 'Bob',
      lastName: 'Moreau',
      phoneNumber: '+22672334455',
      phoneVerified: true,
      isEmailVerified: true,
      role: 'attendee',
      studentId: 'STU-002',
      avatarUrl: 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=200&q=80',
      refreshTokens: [],
    },
    {
      email: 'charlie@student.edu',
      passwordHash: await bcrypt.hash('Charlie@1234!', salt),
      fullName: 'Charlie Simon',
      firstName: 'Charlie',
      lastName: 'Simon',
      phoneNumber: '+22670998877',
      phoneVerified: true,
      isEmailVerified: true,
      role: 'attendee',
      studentId: 'STU-003',
      avatarUrl: 'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?w=200&q=80',
      refreshTokens: [],
    },
    {
      email: 'diana@student.edu',
      passwordHash: await bcrypt.hash('Diana@1234!', salt),
      fullName: 'Diana Laurent',
      firstName: 'Diana',
      lastName: 'Laurent',
      phoneNumber: '+22677112244',
      phoneVerified: true,
      isEmailVerified: true,
      role: 'attendee',
      studentId: 'STU-004',
      avatarUrl: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=200&q=80',
      refreshTokens: [],
    },
  ]);

  console.log('👤 Users created:');
  console.log('  Admin:      admin@eventpass.app / Admin@1234!');
  console.log('  Organizer1: organizer1@uni.edu / Org@1234!');
  console.log('  Organizer2: organizer2@uni.edu / Org@1234!');
  console.log('  Door Staff: doorstaff@uni.edu / Door@1234!');
  console.log('  Attendees:  alice/bob/charlie/diana@student.edu / <Name>@1234!\n');

  // ─── Create Clubs ────────────────────────────────────────────────────────────
  const [techClub, artClub, musicClub, sportsClub] = await Club.insertMany([
    {
      name: 'Club Informatique & IA',
      description: 'Le club des passionnés de technologie, d\'intelligence artificielle et de développement logiciel.',
      category: 'technology',
      ownerId: organizer1!._id,
      isVerified: true,
      members: [
        { userId: organizer1!._id, role: 'leader' },
        { userId: organizer2!._id, role: 'member' },
      ],
    },
    {
      name: 'Club Arts & Culture',
      description: 'Découvrez et partagez votre passion pour les arts, la culture et les expressions créatives.',
      category: 'arts',
      ownerId: organizer2!._id,
      isVerified: true,
      members: [
        { userId: organizer2!._id, role: 'leader' },
      ],
    },
    {
      name: 'Bureau des Fêtes & Musique (BFM)',
      description: 'Organisation des plus grands concerts live, scènes acoustiques et festivals festifs du campus.',
      category: 'social',
      ownerId: organizer1!._id,
      isVerified: true,
      members: [
        { userId: organizer1!._id, role: 'leader' },
      ],
    },
    {
      name: 'Association Sportive Universitaire',
      description: 'Le sport universitaire à l\'honneur : tournois inter-facultés, championnats et athlétisme.',
      category: 'sports',
      ownerId: organizer2!._id,
      isVerified: true,
      members: [
        { userId: organizer2!._id, role: 'leader' },
      ],
    },
  ]);

  console.log('🏛️  Clubs created: Tech Club, Art Club, BFM, Sports Club\n');

  const now = new Date();

  // ─── Create Events strictly matching categories & images (Fixed in January, Cap > 50, No waitlist) ─────
  const [concertEvent, soireeEvent, aiConf, sportEvent, festivalEvent, formationEvent, galaCeremonie] = await Event.insertMany([
    // 1. Concert (Payant - 2500 FCFA, 350 places > 50, Janvier 2027)
    {
      clubId: musicClub!._id,
      title: 'Concert Live Campus Acoustic 2027',
      description: 'Une soirée musicale d\'exception avec nos meilleurs groupes étudiants, orchestres acoustiques et artistes invités. Scène couverte et son immersif.',
      venue: 'Théâtre de Verdure du Campus',
      category: 'concert',
      startDate: new Date('2027-01-15T20:00:00.000Z'),
      endDate: new Date('2027-01-15T23:30:00.000Z'),
      capacity: 350,
      registeredCount: 3,
      checkedInCount: 0,
      status: 'published',
      price: 2500,
      imageUrl: 'https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=800&q=80',
      galleryUrls: [
        'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=800&q=80',
        'https://images.unsplash.com/photo-1465847899084-d164df4dedc6?w=800&q=80',
        'https://images.unsplash.com/photo-1429962714451-bb934ecdc4ec?w=800&q=80',
      ],
      speakers: ['Le Collectif Jazz Campus', 'DJ Sarah Miller', 'Acoustic Trio'],
      organizerContact: 'contact@bfm-campus.org',
      doorStaffIds: [doorStaff!._id],
      waitingList: [],
      createdBy: organizer1!._id,
    },

    // 2. Soirée (Payant - 2000 FCFA, 500 places > 50, Janvier 2027)
    {
      clubId: musicClub!._id,
      title: 'Grande Nuit Festive d\'Intégration BDE 2027',
      description: 'La soirée officielle de bienvenue ! DJ sets électro, piste de danse géante, jeux de lumière laser et bar sans alcool pour célébrer l\'année universitaire.',
      venue: 'Halle Polyvalente des Fêtes',
      category: 'soiree',
      startDate: new Date('2027-01-16T21:00:00.000Z'),
      endDate: new Date('2027-01-17T04:00:00.000Z'),
      capacity: 500,
      registeredCount: 1,
      checkedInCount: 0,
      status: 'published',
      price: 2000,
      imageUrl: 'https://images.unsplash.com/photo-1516450360452-9312f5e86fc7?w=800&q=80',
      galleryUrls: [
        'https://images.unsplash.com/photo-1492684223066-81342ee5ff30?w=800&q=80',
        'https://images.unsplash.com/photo-1501386761578-eac5c94b800a?w=800&q=80',
      ],
      speakers: ['DJ Axel V', 'Crew BDE SoundSystem'],
      organizerContact: 'bde@eventpass.app',
      doorStaffIds: [doorStaff!._id],
      waitingList: [],
      createdBy: organizer1!._id,
    },

    // 3. Conférence (Gratuit - 0 FCFA, 250 places > 50, Janvier 2027)
    {
      clubId: techClub!._id,
      title: 'Conférence IA & Éthique : L\'Avenir de la Tech',
      description: 'Une conférence de haut niveau sur les enjeux éthiques de l\'intelligence artificielle, les modèles génératifs et l\'impact sur l\'emploi avec des chercheurs internationaux.',
      venue: 'Amphi B, Bâtiment Principal',
      category: 'conference',
      startDate: new Date('2027-01-19T14:00:00.000Z'),
      endDate: new Date('2027-01-19T18:00:00.000Z'),
      capacity: 250,
      registeredCount: 1,
      checkedInCount: 0,
      status: 'published',
      price: 0,
      imageUrl: 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800&q=80',
      galleryUrls: [
        'https://images.unsplash.com/photo-1505373877841-8d25f7d46678?w=800&q=80',
        'https://images.unsplash.com/photo-1515187029135-18ee286d815b?w=800&q=80',
      ],
      speakers: ['Pr. Alain Kaboré (DeepMind Research)', 'Dr. Hélène Mercier (INRIA)', 'Karim Sanogo (AI Lead)'],
      organizerContact: 'ia-conference@uni.edu',
      doorStaffIds: [doorStaff!._id],
      waitingList: [],
      createdBy: organizer1!._id,
    },

    // 4. Sport (Payant - 1000 FCFA, 400 places > 50, Janvier 2027)
    {
      clubId: sportsClub!._id,
      title: 'Tournoi Inter-Facultés de Football & Athlétisme 2027',
      description: 'Grand tournoi sportif inter-filières ! Venez supporter les équipes de sciences, médecine et droit sur le grand stade universitaire. Buvette et animations supporters.',
      venue: 'Stade Omnisports Universitaire',
      category: 'sport',
      startDate: new Date('2027-01-21T09:00:00.000Z'),
      endDate: new Date('2027-01-21T18:00:00.000Z'),
      capacity: 400,
      registeredCount: 1,
      checkedInCount: 0,
      status: 'published',
      price: 1000,
      imageUrl: 'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?w=800&q=80',
      galleryUrls: [
        'https://images.unsplash.com/photo-1431324155629-1a6deb1dec8d?w=800&q=80',
        'https://images.unsplash.com/photo-1461896836934-ffe607ba8211?w=800&q=80',
      ],
      speakers: ['Coach Moussa Traoré', 'Arbitres Fédéraux Universitaires'],
      organizerContact: 'sport@uni.edu',
      doorStaffIds: [doorStaff!._id],
      waitingList: [],
      createdBy: organizer2!._id,
    },

    // 5. Festival (Payant - 3000 FCFA, 600 places > 50, Janvier 2027)
    {
      clubId: artClub!._id,
      title: 'Festival des Arts, Musiques & Traditions 2027',
      description: 'Trois jours de festivités culturelles : expositions de sculptures et toiles, danses traditionnelles, scènes de percussions et défilé des créations étudiantes.',
      venue: 'Esplanade Centrale & Galerie des Arts',
      category: 'festival',
      startDate: new Date('2027-01-23T10:00:00.000Z'),
      endDate: new Date('2027-01-25T22:00:00.000Z'),
      capacity: 600,
      registeredCount: 1,
      checkedInCount: 0,
      status: 'published',
      price: 3000,
      imageUrl: 'https://images.unsplash.com/photo-1533174072545-7a4b6ad7a6c3?w=800&q=80',
      galleryUrls: [
        'https://images.unsplash.com/photo-1506157786151-b8491531f063?w=800&q=80',
        'https://images.unsplash.com/photo-1468234845398-a58334467d5e?w=800&q=80',
      ],
      speakers: ['Troupe Nationale de Percussion', 'Atelier Danse Contemporaine', 'Artistes Plasticiens'],
      organizerContact: 'arts-culture@uni.edu',
      doorStaffIds: [doorStaff!._id],
      waitingList: [],
      createdBy: organizer2!._id,
    },

    // 6. Formation (Gratuit - 0 FCFA, 120 places > 50, Janvier 2027)
    {
      clubId: techClub!._id,
      title: 'Bootcamp & Workshop Flutter, BLoC & Cloud 2027',
      description: 'Atelier pratique intensif pour concevoir et déployer des applications mobiles modernes avec Flutter, la Clean Architecture et MongoDB.',
      venue: 'Laboratoire Informatique Salle 204',
      category: 'formation',
      startDate: new Date('2027-01-27T09:00:00.000Z'),
      endDate: new Date('2027-01-27T17:00:00.000Z'),
      capacity: 120,
      registeredCount: 1,
      checkedInCount: 0,
      status: 'published',
      price: 0,
      imageUrl: 'https://images.unsplash.com/photo-1531482615713-2afd69097998?w=800&q=80',
      galleryUrls: [
        'https://images.unsplash.com/photo-1522202176988-66273c2fd55f?w=800&q=80',
        'https://images.unsplash.com/photo-1517048676732-d65bc937f952?w=800&q=80',
      ],
      speakers: ['Ingénieur Formateur Mobile Senior', 'DevOps Specialist'],
      organizerContact: 'formation@eventpass.app',
      doorStaffIds: [doorStaff!._id],
      waitingList: [],
      createdBy: organizer1!._id,
    },

    // 7. Cérémonie (Payant - 5000 FCFA, 450 places > 50, Janvier 2027)
    {
      clubId: artClub!._id,
      title: 'Gala & Cérémonie de Remise des Diplômes Promotion 2027',
      description: 'Cérémonie solennelle de collation des grades suivie du traditionnel cocktail de prestige et du bal des lauréats.',
      venue: 'Grand Palais des Congrès Universitaire',
      category: 'ceremonie',
      startDate: new Date('2027-01-30T16:00:00.000Z'),
      endDate: new Date('2027-01-30T23:30:00.000Z'),
      capacity: 450,
      registeredCount: 1,
      checkedInCount: 0,
      status: 'published',
      price: 5000,
      imageUrl: 'https://images.unsplash.com/photo-1523050854058-8df90110c9f1?w=800&q=80',
      galleryUrls: [
        'https://images.unsplash.com/photo-1541339907198-e08756dedf3f?w=800&q=80',
        'https://images.unsplash.com/photo-1627556704290-2b1f5853ff78?w=800&q=80',
      ],
      speakers: ['Président de l\'Université', 'Doyen des Facultés', 'Parrain d\'Honneur'],
      organizerContact: 'ceremonies@uni.edu',
      doorStaffIds: [doorStaff!._id],
      waitingList: [],
      createdBy: organizer2!._id,
    },
  ]);

  console.log('📅 Events created for all 7 required categories (Janvier 2027, Cap > 50, No waitlist):');
  console.log('  1. Concert    → Concert Live Campus Acoustic 2027 (Payant 2500 F, 350 places)');
  console.log('  2. Soirée     → Grande Nuit Festive d\'Intégration BDE 2027 (Payant 2000 F, 500 places)');
  console.log('  3. Conférence → Conférence IA & Éthique (Gratuit, 250 places)');
  console.log('  4. Sport      → Tournoi Inter-Facultés de Football (Payant 1000 F, 400 places)');
  console.log('  5. Festival   → Festival des Arts & Traditions (Payant 3000 F, 600 places)');
  console.log('  6. Formation  → Bootcamp Flutter & Cloud (Gratuit, 120 places)');
  console.log('  7. Cérémonie  → Gala & Remise des Diplômes 2027 (Payant 5000 F, 450 places)\n');
  // ─── Create Tickets ───────────────────────────────────────────────────────────
  const ticketsData = [
    { eventId: concertEvent!._id.toString(), userId: attendees[0]!._id.toString() },
    { eventId: concertEvent!._id.toString(), userId: attendees[1]!._id.toString() },
    { eventId: soireeEvent!._id.toString(), userId: attendees[0]!._id.toString() },
    { eventId: aiConf!._id.toString(), userId: attendees[0]!._id.toString() },
    { eventId: sportEvent!._id.toString(), userId: attendees[2]!._id.toString() },
    { eventId: festivalEvent!._id.toString(), userId: attendees[3]!._id.toString() },
    { eventId: formationEvent!._id.toString(), userId: attendees[0]!._id.toString() },
    { eventId: galaCeremonie!._id.toString(), userId: attendees[1]!._id.toString() },
  ];

  const tickets = await Promise.all(ticketsData.map(async ({ eventId, userId }) => {
    const ticketId = new mongoose.Types.ObjectId().toString();
    const ticketNumber = generateTicketNumber();
    const timestamp = Date.now();
    const qrPayload = generateSignedQRPayload({ ticketId, ticketNumber, eventId, userId, timestamp });
    const signature = signTicketData({ ticketId, ticketNumber, eventId, userId, timestamp });
    return Ticket.create({
      _id: new mongoose.Types.ObjectId(ticketId),
      eventId: new mongoose.Types.ObjectId(eventId),
      userId: new mongoose.Types.ObjectId(userId),
      ticketNumber,
      status: 'issued',
      qrPayload,
      signature,
    });
  }));

  console.log(`🎫 Tickets created: ${tickets.length} tickets with signed QR payloads\n`);

  console.log('✅ Seed complete! Demo credentials:');
  console.log('══════════════════════════════════════════════════════════════════');
  console.log('  ADMIN      → admin@eventpass.app / Admin@1234!');
  console.log('  ORGANIZER  → organizer1@uni.edu / Org@1234!');
  console.log('  DOOR STAFF → doorstaff@uni.edu / Door@1234!');
  console.log('  ATTENDEE   → alice@student.edu / Alice@1234!');
  console.log('  ATTENDEE 2 → bob@student.edu / Bob@1234!');
  console.log('══════════════════════════════════════════════════════════════════\n');

  await mongoose.disconnect();
}

seed().catch((err) => {
  console.error('❌ Seed failed:', err);
  process.exit(1);
});
