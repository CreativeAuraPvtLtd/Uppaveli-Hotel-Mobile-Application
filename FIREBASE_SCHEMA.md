# Firebase Schema Reference

## Auth Providers

Email/Password, Google, Apple Sign-In.

## Firestore Collections

### `users/{uid}`

| Field | Type | Notes |
|-------|------|-------|
| `uid` | `string` | Same as doc ID |
| `email` | `string` | |
| `displayName` | `string` | |
| `phoneNumber` | `string` | |
| `photoURL` | `string?` | Firebase Storage URL |
| `createdAt` | `Timestamp` | |
| `lastLoginAt` | `Timestamp` | |
| `loginMethod` | `string` | `email` / `google` / `apple` |
| `totalBookings` | `number` | Default 0 |
| `lastBookingDate` | `Timestamp?` | |
| `dateOfBirth` | `Timestamp?` | |
| `nationality` | `string?` | |
| `language` | `string?` | |

**Subcollection:** `users/{uid}/favorites/{id}`

| Field | Type |
|-------|------|
| `id` | `string` |
| `type` | `string` — `room` / `spa` / `dining` / `activity` |
| `name` | `string` |
| `imageUrl` | `string` |
| `price` | `number` |
| `details` | `map` |
| `addedAt` | `string` — ISO 8601 |

### `admins/{uid}`

| Field | Type |
|-------|------|
| `isAdmin` | `boolean` |
| `createdAt` | `Timestamp` |

Admin check in rules: `exists(/databases/$(database)/documents/admins/$(request.auth.uid))`

Seed via `functions/seed-admins.js`.

### `bookings/{id}` (auto-ID)

| Field | Type | Notes |
|-------|------|-------|
| `userId` | `string` | |
| `email` | `string` | |
| `guestName` | `string?` | |
| `phone` | `string?` | |
| `roomName` | `string?` | |
| `checkIn` | `Timestamp` | |
| `checkOut` | `Timestamp` | |
| `adults` | `number` | Default 1 |
| `children` | `number` | Default 0 |
| `total` | `number?` | |
| `price` | `number?` | Fallback for total |
| `status` | `string` | `pending` / `confirmed` / `cancelled` / `completed` |
| `createdAt` | `Timestamp` | `request.time` on create |

`onCreate` trigger sends confirmation email + admin notification.

### `spa_appointments/{id}` (auto-ID)

| Field | Type |
|-------|------|
| `userId` | `string` — UID or `guest` |
| `serviceName` | `string` |
| `date` | `Timestamp` |
| `time` | `string` |
| `totalAmount` | `number` |
| `status` | `string` — same as bookings |
| `imageUrl` | `string?` |

### `activity_bookings/{id}` (auto-ID)

Same shape as `spa_appointments` with `activityName` instead of `serviceName`.

### `room_service_orders/{id}` (auto-ID)

| Field | Type |
|-------|------|
| `userId` | `string` |
| `status` | `string` |
| `createdAt` | `Timestamp` |

### `reviews/{id}` (auto-ID)

| Field | Type |
|-------|------|
| `userId` | `string` |
| `itemId` | `string` |
| `itemType` | `string` |
| `rating` | `number` |
| `createdAt` | `Timestamp` — `request.time` on create |

Public read. Owner can update/delete.

### `loyalty_transactions/{id}` (auto-ID)

| Field | Type |
|-------|------|
| `userId` | `string` |
| `createdAt` | `Timestamp` |

Read own. All writes admin-only.

### Catalog Collections (public read, admin write)

**`rooms/{id}`**

| Field | Type |
|-------|------|
| `name`, `slug`, `description`, `location` | `string` |
| `price`, `sqft`, `guests` | `number` |
| `rating` | `number` (0-5) |
| `reviews` | `number` |
| `bedType`, `viewType` | `string` |
| `images`, `features` | `array<string>` |
| `available` | `boolean` |
| `bookingUrl` | `string` |
| `createdAt`, `updatedAt` | `Timestamp` |

**`spa_services/{id}`**

| Field | Type |
|-------|------|
| `name`, `subtitle`, `category`, `description` | `string` |
| `categoryColor` | `string` — hex |
| `rating` | `number` |
| `reviews` | `number` |
| `imageUrl` | `string` |
| `pricing` | `array<{duration: string, price: number, currency: string}>` |
| `duration`, `price`, `priceUnit` | Legacy fields |

**`activities/{id}`**

| Field | Type |
|-------|------|
| `name`, `category`, `description`, `difficulty` | `string` |
| `categoryColor` | `string` — hex |
| `rating`, `reviews`, `price` | `number` |
| `priceUnit`, `duration`, `imageUrl` | `string` |
| `included`, `toBring`, `availableTimes`, `gallery` | `array<string>` |

**`restaurants/{id}`**

| Field | Type |
|-------|------|
| `name`, `cuisine`, `hours`, `priceRange`, `description`, `imageUrl` | `string` |
| `features`, `gallery` | `array<string>` |
| `menuHighlights` | `map<string, array<string>>` |

**`menu_items/{id}`**

| Field | Type |
|-------|------|
| `name`, `description`, `category`, `type`, `imageUrl` | `string` |
| `price` | `number` |
| `currency` | `string` — default `LKR` |
| `volume` | `string?` |
| `isAvailable` | `boolean` |
| `type` | `beverage` / `food` |

**`room_service_menu/{id}`**, **`facilities/{id}`**, **`onsite_locations/{id}`** — public read, admin write.

`onsite_locations` has `type` field: `dining` / `facility` / `spa`, plus `isFeatured: boolean`.

### `notifications/{id}` (auto-ID)

| Field | Type |
|-------|------|
| `title` | `string` |
| `message` | `string` |
| `createdAt` | `Timestamp` |
| `isActive` | `boolean` |

`onCreate` trigger sends FCM push to all registered devices.

### `user_tokens/{tokenHash}`

| Field | Type |
|-------|------|
| `token` | `string` — FCM token |
| `userId` | `string` — UID or `anonymous` |
| `platform` | `string` — `ios` / `android` |
| `createdAt`, `updatedAt` | `Timestamp` — server |

Open read/write (devices self-register).

### `mail/{id}` (auto-ID)

Written by Cloud Functions only. Consumed by Firebase Trigger Email extension.

| Field | Type |
|-------|------|
| `to` | `string` |
| `message.subject` | `string` |
| `message.html` | `string` |

### `app_versions/current`

| Field | Type |
|-------|------|
| `version` | `string` — e.g. `1.0.6` |
| `buildNumber` | `number` |
| `isMandatory` | `boolean` |
| `updateMessage` | `string` |
| `updateUrl` | `string` |
| `releaseDate` | `Timestamp` |

### `settings/pricing`

| Field | Type |
|-------|------|
| `taxRate` | `number` — decimal (0.10 = 10%) |
| `fixedFee` | `number` |

### `promocodes/{CODE}`

Doc ID = uppercased promo code.

| Field | Type |
|-------|------|
| `active` | `boolean` |
| `type` | `string` — `amount` / `percent` |
| `value` | `number` |

## Security Rules Summary

| Collection | Public Read | Owner Read | Owner Create | Owner Update | Admin Full |
|---|:-:|:-:|:-:|:-:|:-:|
| `users` | | x | x | x (limited) | x |
| `admins` | | | | | x |
| `bookings` | | x | x (pending only) | | x |
| `spa_appointments` | | x | x + guest | | x |
| `activity_bookings` | | x | x | | x |
| `room_service_orders` | | x | x | | x |
| `reviews` | x | x | x | x (own) | x |
| `loyalty_transactions` | | x | | | x |
| Catalog collections | x | | | | x |
| `notifications` | x | | | | x |
| `user_tokens` | x | x | x | x | x |
| `mail` | | | | | read only |
| `app_versions` | x | | | | x |

Default: deny all.

## Composite Indexes

Defined in `firestore.indexes.json`:

| Collection | Fields |
|---|---|
| `bookings` | `userId` ASC, `createdAt` DESC |
| `bookings` | `status` ASC, `checkIn` ASC |
| `bookings` | `checkIn` ASC, `status` ASC |
| `spa_appointments` | `userId` ASC, `date` DESC |
| `spa_appointments` | `status` ASC, `date` ASC |
| `activity_bookings` | `userId` ASC, `date` DESC |
| `activity_bookings` | `status` ASC, `date` ASC |
| `room_service_orders` | `userId` ASC, `createdAt` DESC |
| `room_service_orders` | `status` ASC, `createdAt` DESC |
| `reviews` | `itemId` ASC, `createdAt` DESC |
| `reviews` | `itemType` ASC, `rating` DESC |
| `loyalty_transactions` | `userId` ASC, `createdAt` DESC |

## Storage

Rules: `/users/{userId}/**` — read/write by owner only. Everything else denied.

Structure: `/users/{uid}/profile.jpg`

## Cloud Functions

Runtime: Node.js 18, `firebase-functions` v5.

| Function | Trigger | Action |
|---|---|---|
| `sendBookingConfirmation` | `onCreate` on `/bookings/{id}` | Writes to `/mail` for guest email, sends admin notification |
| `sendPushNotification` | `onCreate` on `/notifications/{id}` | Multicasts FCM to all `/user_tokens`, cleans expired tokens |

Seed scripts: `seed-admins.js`, `seed-app-version.js` (run with `node` from `functions/`).

## Firebase Extensions

**Trigger Email from Firestore** — watches `/mail` collection, sends via configured SMTP.

## Entity Relationships

```
users (1) ── (N) bookings ── triggers → mail
  ├── favorites (N)
  ├── (N) spa_appointments
  ├── (N) activity_bookings
  ├── (N) room_service_orders
  ├── (N) reviews
  ├── (N) loyalty_transactions
  └── (N) user_tokens

admins ← security rules admin checks

Catalog (read-only): rooms, spa_services, activities, facilities,
  onsite_locations, room_service_menu, restaurants, menu_items, notifications

Config: app_versions, settings, promocodes
```
