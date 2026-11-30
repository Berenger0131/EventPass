# EventPass 🎟️ – Plateforme de Billetterie & Événements de Campus

> **Projet L3 Informatique – Sujet T8 : Gestion d'Événements & Contrôle d'Accès Sécurisé**
> Monorepo complet comprenant une API REST Node.js/TypeScript/Express 5 et une Application Mobile Flutter (Clean Architecture, BLoC, Scanner QR, Offline Check-in avec Outbox Pattern).

---

## 📌 Sommaire
1. [Présentation & Périmètre Métier](#1-présentation--périmètre-métier)
2. [Acteurs & Rôles](#2-acteurs--rôles)
3. [Règles Métier Strictes Imposées](#3-règles-métier-strictes-imposées)
4. [Fonctionnalité Avancée : Offline Check-in (Outbox Pattern)](#4-fonctionnalité-avancée--offline-check-in-outbox-pattern)
5. [Architecture Technique & Stack](#5-architecture-technique--stack)
6. [Structure du Monorepo](#6-structure-du-monorepo)
7. [Installation & Lancement Rapide](#7-installation--lancement-rapide)
8. [Comptes de Démonstration (Seed)](#8-comptes-de-démonstration-seed)
9. [Scénario de Démonstration pour la Soutenance](#9-scénario-de-démonstration-pour-la-soutenance)
10. [Pipeline CI/CD & Tests Automatisés](#10-pipeline-cicd--tests-automatisés)

---

## 1. Présentation & Périmètre Métier

Sur un campus universitaire, la gestion des inscriptions et du contrôle d'accès aux événements associatifs souffre régulièrement :
- de **surbooking** et de dépassement des jauges de sécurité ;
- de **fraude et contrefaçon** par capture d'écran ou double passage de billets ;
- d'**embouteillages à l'entrée** lors de coupures réseau (sous-sols, amphis non couverts) ;
- de **perte de places** faute d'un mécanisme automatisé de promotion des désistements.

**EventPass** apporte une réponse complète, concurrente, cryptographiquement invulnérable et tolérante aux pannes réseau.

---

## 2. Acteurs & Rôles

| Rôle | Identifiant | Description & Privilèges |
| :--- | :--- | :--- |
| **Participant / Étudiant** | `attendee` | Parcourt le flux d'événements, filtre par catégorie/recherche, réserve sa place en temps réel, affiche son billet avec QR Code signé HMAC-SHA256, annule sa réservation ou rejoint la liste d'attente FIFO. |
| **Organisateur** | `organizer` | Administre son club étudiant, publie et configure ses événements (jauge, dates, lieu), consulte le tableau de bord analytique (taux d'entrées, liste d'attente, graphiques d'affluence). |
| **Staff de Porte** | `door_staff` | Scanne les billets à l'entrée via la caméra (`mobile_scanner`), valide instantanément les QR codes (anti-fraude), fonctionne en mode connecté ou hors-ligne (Outbox Pattern) et synchronise les scans en bloc. |
| **Administrateur** | `admin` | Supervision globale de la plateforme, validation / habilitation des clubs étudiants sur le campus. |

---

## 3. Règles Métier Strictes Imposées

### 🔒 1. Unicité absolue du check-in
Un billet validé passe immédiatement à l'état `used`. Une collection MongoDB `checkIns` dédiée garantit avec un index unique `{ ticketId: 1 }` qu'aucun billet ne peut être enregistré deux fois. Toute tentative ultérieure de réutilisation renvoie un code HTTP `409 Conflict` (`ALREADY_CHECKED_IN`).

### 🔑 2. Signature cryptographique des QR codes
Les billets ne contiennent pas un simple identifiant lisible : ils encapsulent un payload JSON Base64 scellé par une **signature HMAC SHA-256** calculée avec une clé secrète serveur :
```json
{
  "ticketId": "65b...",
  "ticketNumber": "EP-8X9Y2Z1A",
  "eventId": "65a...",
  "userId": "65c...",
  "timestamp": 1732471200000,
  "signature": "d3b07384d113edec49eaa6238ad5ff00..."
}
```
La vérification est réalisée avec `crypto.timingSafeEqual` pour neutraliser les attaques temporelles (timing attacks).

### ⚡ 3. Prévention absolue du surbooking (Concurrency-Safe)
La réservation s'exécute de façon atomique au niveau du moteur de stockage MongoDB sans passerelle transactionnelle bloquante :
```typescript
const updatedEvent = await Event.findOneAndUpdate(
  {
    _id: eventId,
    status: 'published',
    $expr: { $lt: ['$registeredCount', '$capacity'] }
  },
  { $inc: { registeredCount: 1 } },
  { new: true }
);
```
Même sous un afflux massif de requêtes concurrentes (race conditions), la capacité maximale ne peut jamais être dépassée.

### ⏱️ 4. Promotion automatique de la liste d'attente (FIFO)
En cas d'annulation (`DELETE /api/v1/tickets/:id`) :
1. Le compteur `registeredCount` est décrémenté atomiquement (`$inc: -1`).
2. Si la `waitingList` contient des étudiants, le premier inscrit (FIFO) est dépilé.
3. Un billet officiel lui est automatiquement émis avec son QR code signé.

---

## 4. Fonctionnalité Avancée : Offline Check-in (Outbox Pattern)

### Le Problème
À l'entrée d'un amphithéâtre ou d'un sous-sol, le réseau cellulaire ou Wi-Fi peut faiblir ou être saturé par la foule. Un système dépendant du cloud bloquerait la file d'attente.

### La Solution EventPass (Outbox Pattern)
```
[Staff Mobile Scanner]
       │
       ▼ Décodage QR & vérification structurelle locale
       │
  (Réseau OK ?)
   ├── Oui ──► POST /api/v1/checkin/verify ──► [MongoDB CheckIn instantané]
   │
   └── Non ──► Enregistrement dans la file Outbox locale (SharedPreferences/Hive)
               ├── Vérification anti-doublon dans la file locale
               ├── Feedback visuel "Billet validé hors-ligne (Outbox)"
               │
               ▼ (Retour du réseau)
               POST /api/v1/checkin/sync ──► Batch atomique côté serveur
```

- **Détection automatique ou manuelle** : Un interrupteur dans l'application permet de forcer le mode hors-ligne ou de basculer automatiquement lors d'une `NetworkException`.
- **Anti-doublon local** : Un même billet présenté deux fois en mode hors-ligne est immédiatement intercepté et refusé localement.
- **Synchronisation par lot** : L'écran `OutboxSyncPage` affiche les scans en attente, leur horodatage exact de passage (`deviceTimestamp`) et permet la synchronisation en un clic.

---

## 5. Architecture Technique & Stack

### Backend API
- **Runtime** : Node.js 24+, Express 5, TypeScript en mode strict.
- **Base de données** : MongoDB avec ODM Mongoose (index composés, TTL tokens, contraintes d'unicité).
- **Sécurité** : Helmet, Express Rate Limiting, validation Zod avec assainissement des entrées, Bcrypt (salt rounds: 12).
- **Authentification** : Paires de tokens rotatifs JWT (Access Token 15m + Refresh Token 7j persisté sous forme de hash SHA-256 révoquable).
- **Tests** : Jest, Supertest et MongoDB Memory Server.

### Application Mobile (Flutter)
- **Architecture** : Clean Architecture stricte (Domain / Data / Presentation).
- **State Management** : `flutter_bloc` (AuthBloc, EventsBloc, TicketsBloc, CheckInBloc).
- **Navigation** : `go_router` avec guards réactifs et barre de navigation adaptative selon le rôle.
- **Stockage Sécurisé & Cache** : `flutter_secure_storage` (Keystore / Keyring pour les tokens JWT), `shared_preferences` (Outbox queue et cache événements).
- **Scanner & QR** : `mobile_scanner` (caméra avec gestion torche et bascule) et `qr_flutter` (rendu vectoriel du QR code signé).
- **4 États UI systématiques** : Loading, Empty, Error + Retry, Content.

---

## 6. Structure du Monorepo

```
EVENT_PASS/
├── .github/
│   └── workflows/
│       └── ci.yml               # Pipeline GitHub Actions (API + Flutter)
├── api/                         # Backend Node.js / Express 5 / TypeScript
│   ├── src/
│   │   ├── config/              # Configuration (env, mongoose)
│   │   ├── middleware/          # auth, role, validation Zod, error, rate-limit
│   │   ├── modules/
│   │   │   ├── auth/            # Inscription, login, refresh tokens rotatifs
│   │   │   ├── clubs/           # CRUD clubs, validation admin
│   │   │   ├── events/          # Événements, recherche texte, filtres
│   │   │   ├── tickets/         # Réservation atomique, signature QR, waitlist FIFO
│   │   │   ├── checkin/         # Vérification unitaire & synchronisation Outbox
│   │   │   ├── dashboard/       # Métriques analytiques club en temps réel
│   │   │   └── users/           # Modèle utilisateur et rôles
│   │   ├── utils/               # Crypto HMAC-SHA256, erreurs métier
│   │   ├── __tests__/           # Tests d'intégration Supertest
│   │   ├── app.ts & server.ts   # Point d'entrée serveur
│   │   └── seed.ts              # Données de démonstration
│   └── package.json
│
├── app/                         # Application Mobile Flutter
│   ├── lib/
│   │   ├── core/                # Thème, API client Dio, storage sécurisé, widgets d'états
│   │   ├── features/
│   │   │   ├── auth/            # Login, inscription, profil
│   │   │   ├── events/          # Fil d'actualité, filtres, détails, réservation
│   │   │   ├── tickets/         # Mes Billets, détail du pass avec QR vectoriel
│   │   │   ├── checkin/         # Scanner caméra, boîte d'envoi Outbox
│   │   │   ├── organizer/       # Tableau de bord club, création d'événement
│   │   │   ├── admin/           # Validation des clubs campus
│   │   │   └── navigation/      # Barre de navigation adaptative par rôle
│   │   ├── injection.dart       # Service Locator GetIt
│   │   └── main.dart & app.dart # Démarrage et routes GoRouter
│   ├── test/                    # Tests unitaires et bloc_test
│   └── pubspec.yaml
│
└── docs/
    └── DESIGN.md                # Spécifications complètes & M1
```

---

## 7. Installation & Lancement Rapide

### Prérequis
- Node.js 24+ et npm
- Flutter 3.50+
- MongoDB local (ou instance Atlas)

### 1. Démarrage de l'API
```bash
cd api
npm install

# Créer le fichier .env (si non existant)
cp .env.example .env

# Lancer la suite de tests automatisés (18 tests)
npm test

# Peupler la base avec les données de démonstration
npm run seed

# Démarrer le serveur en mode développement
npm run dev
# L'API tourne sur http://localhost:5000/api/v1
```

### 2. Démarrage de l'Application Mobile Flutter
```bash
cd app
flutter pub get

# Vérifier la qualité du code
dart format --output=none --set-exit-if-changed .
flutter analyze

# Lancer la suite de tests (17 tests bloc & unitaires)
flutter test

# Lancer l'application
flutter run
```

---

## 8. Comptes de Démonstration (Seed)

| Rôle | Email | Mot de passe | Description |
| :--- | :--- | :--- | :--- |
| **Admin** | `admin@eventpass.app` | `Admin@1234!` | Accès complet, validation des clubs. |
| **Organisateur** | `organizer1@uni.edu` | `Org@1234!` | Responsable Club Informatique, gestion événements. |
| **Staff Entrée** | `doorstaff@uni.edu` | `Door@1234!` | Contrôle d'accès à la porte, scanner QR. |
| **Étudiant 1** | `alice@student.edu` | `Alice@1234!` | Participant avec billet déjà émis. |
| **Étudiant 2** | `bob@student.edu` | `Bob@1234!` | Participant sur liste d'attente FIFO. |

---

## 9. Scénario de Démonstration pour la Soutenance

### Étape 1 : Découverte & Réservation Concurrente (Alice)
1. Connexion avec `alice@student.edu`.
2. Navigation dans le catalogue : recherche, filtre par catégorie ("Tech", "Soirée").
3. Consultation du détail d'un événement avec jauge dynamique.
4. Réservation immédiate d'une place : obtention du billet officiel avec QR code signé cryptographiquement.

### Étape 2 : Prévention du Surbooking & File d'Attente FIFO (Bob)
1. Connexion avec `bob@student.edu`.
2. Sélection d'un événement affichant **COMPLET**.
3. Clic sur **"Rejoindre la file d'attente (FIFO)"**.
4. Déconnexion / retour sur Alice : Alice clique sur **"Annuler ma réservation"**.
5. Le serveur décrémente atomiquement la jauge et promeut immédiatement Bob en lui créant son billet officiel.

### Étape 3 : Contrôle d'Accès & Anti-Fraude (Door Staff)
1. Connexion avec `doorstaff@uni.edu`.
2. Accès direct au **Scanner de Billets**.
3. Scan du billet d'Alice : écran vert **"Entrée Validée !"**.
4. Deuxième tentative de scan du même billet : écran rouge immédiat **"Billet Déjà Utilisé (409 Conflict)"**.
5. Tentative de falsification de QR code : refus immédiat pour **"Signature cryptographique invalide"**.

### Étape 4 : Démonstration du Mode Hors-Ligne (Outbox Pattern)
1. Dans le scanner, bascule du toggle **"Mode Hors-ligne"** (simulant une coupure réseau à l'entrée).
2. Scan de billets : validation locale instantanée et mise en file d'attente dans l'Outbox locale.
3. Affichage du badge **"X scan(s) en attente dans l'Outbox"**.
4. Ouverture de l'écran `OutboxSyncPage` et rétablissement de la connexion : clic sur **"Synchroniser"** -> tous les scans sont enregistrés et horodatés sur le serveur.

### Étape 5 : Tableau de Bord & Pilotage (Organisateur & Admin)
1. Connexion avec `organizer1@uni.edu` : consultation du **Tableau de Bord** avec taux de présence en direct, nombre de billets scannés, liste d'attente.
2. Connexion avec `admin@eventpass.app` : vue de supervision et validation des nouveaux clubs étudiants.

---

## 10. Pipeline CI/CD & Tests Automatisés

Le dépôt intègre un workflow GitHub Actions (`.github/workflows/ci.yml`) validant à chaque push et pull request :
- **API** :
  - `npm run typecheck` (TypeScript strict sans `any` implicite)
  - `npm test` (18 tests Supertest couvrant l'authentification, la rotation des tokens, la prévention du surbooking et l'annulation avec promotion FIFO).
- **Mobile** :
  - `dart format --output=none --set-exit-if-changed .`
  - `flutter analyze` (0 avertissement, 0 erreur)
  - `flutter test` (17 tests unitaires et `bloc_test` couvrant les états UI, la gestion d'erreurs et l'Outbox Pattern).
