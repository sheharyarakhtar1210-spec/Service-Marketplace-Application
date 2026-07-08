# Service Marketplace Backend - Complete API Reference

## Base URL

```
http://localhost:3000
```

## Authentication

All protected endpoints require JWT token in Authorization header:

```
Authorization: Bearer <jwt_token>
```

---

## 1. Authentication Module (`/api/auth`)

### Send OTP

```
POST /api/auth/send-otp
Body: { "phone": "1234567890" }
Response: { "message": "OTP sent successfully" }
```

### Verify OTP & Login

```
POST /api/auth/verify-otp
Body: { "phone": "1234567890", "otp": "123456", "role": "client", "name": "John", "email": "john@example.com" }
Response: { "token": "jwt_token", "user": { "id": 1, "phone": "1234567890", "role": "client" } }
```

---

## 2. Services Module (`/api/services`)

### List Services

```
GET /api/services?category=plumbing&search=pipe&pricingType=hourly
Response: [{ "id": 1, "title": "...", "price": 100, ... }]
```

### Get Service

```
GET /api/services/1
```

### Create Service (Provider only)

```
POST /api/services
Headers: Authorization: Bearer <token>
Body: { "title": "Plumbing Service", "description": "...", "category": "plumbing", "pricingType": "hourly", "price": 50 }
```

### Update Service (Provider only)

```
PUT /api/services/1
Headers: Authorization: Bearer <token>
Body: { "price": 60, "isActive": true }
```

### Delete Service (Provider only)

```
DELETE /api/services/1
```

---

## 3. Bookings Module (`/api/bookings`)

### List Bookings

```
GET /api/bookings?status=ACCEPTED
Headers: Authorization: Bearer <token>
Response: [{ "id": 1, "status": "ACCEPTED", "amount": 100, "payment": {...}, ... }]
```

### Get Booking

```
GET /api/bookings/1
```

### Create Booking (Client only)

```
POST /api/bookings
Headers: Authorization: Bearer <token>
Body: { "serviceId": 1, "scheduledStart": "2026-05-10T10:00:00Z", "scheduledEnd": "2026-05-10T12:00:00Z", "details": "..." }
Response: { "id": 1, "status": "CREATED", "payment": {...}, ... }
```

### Update Booking Status

```
PATCH /api/bookings/1/status
Headers: Authorization: Bearer <token>
Body: { "status": "ACCEPTED" }
Valid transitions:
- CREATED → ACCEPTED, CLOSED
- ACCEPTED → IN_PROGRESS, CLOSED
- IN_PROGRESS → COMPLETED, CLOSED
- COMPLETED → CLOSED
```

---

## 4. Payments Module (`/api/payments`)

### Get Payment

```
GET /api/payments/booking/1
Response: { "id": 1, "amount": 100, "status": "HELD", "escrowStatus": "HELD", ... }
```

### Release Escrow (Provider only)

```
PATCH /api/payments/booking/1/release
Requires: booking.status = "COMPLETED" or "CLOSED"
```

### Refund Escrow (Admin only)

```
PATCH /api/payments/booking/1/refund
```

---

## 5. Service Requests Module (`/api/service-requests`)

### List Service Requests

```
GET /api/service-requests?category=electrical&minBudget=100&maxBudget=1000&status=OPEN
Response: [{ "id": 1, "title": "...", "budget": 500, "bids": [...], ... }]
```

### Get Service Request

```
GET /api/service-requests/1
```

### Create Service Request (Client only)

```
POST /api/service-requests
Headers: Authorization: Bearer <token>
Body: { "title": "Fix electrical issue", "description": "...", "category": "electrical", "budget": 500, "currency": "USD" }
```

### Update Service Request (Client only)

```
PATCH /api/service-requests/1
Body: { "title": "Updated title", "budget": 600 }
```

### Close Service Request (Client only)

```
PATCH /api/service-requests/1/close
```

---

## 6. Bidding Module (`/api/service-requests/:serviceRequestId/bids`)

### Get Bids for Request

```
GET /api/service-requests/1/bids
```

### Place Bid (Provider only)

```
POST /api/service-requests/1/bids
Headers: Authorization: Bearer <token>
Body: { "proposedPrice": 450, "description": "I can do it in 2 hours" }
```

### Get Provider Bids

```
GET /api/service-requests/provider/bids
Headers: Authorization: Bearer <token>
```

### Accept Bid (Client only)

```
PATCH /api/service-requests/bid/1/accept
Closes the service request
```

### Reject Bid (Client only)

```
PATCH /api/service-requests/bid/1/reject
```

---

## 7. Disputes Module (`/api/disputes`)

### Create Dispute (Client or Provider)

```
POST /api/disputes
Headers: Authorization: Bearer <token>
Body: { "bookingId": 1, "title": "Service not completed", "description": "Provider didn't show up" }
```

### List My Disputes

```
GET /api/disputes
Response: [{ "id": 1, "status": "OPEN", "resolution": null, ... }]
```

### Get Dispute

```
GET /api/disputes/1
```

---

## 8. Notifications Module (`/api/notifications`)

### Get Notifications

```
GET /api/notifications
```

### Get Unread Notifications

```
GET /api/notifications/unread
```

### Mark as Read

```
PATCH /api/notifications/1/read
```

### Mark All as Read

```
PATCH /api/notifications/mark-all/read
```

### Delete Notification

```
DELETE /api/notifications/1
```

---

## 9. Chat Module (`/api/chat`)

### Get Chat History

```
GET /api/chat/history/1
Response: [{ "id": 1, "content": "...", "senderId": 1, "createdAt": "..." }, ...]
```

### Send Message (REST fallback)

```
POST /api/chat/messages
Headers: Authorization: Bearer <token>
Body: { "bookingId": 1, "receiverId": 2, "content": "Hello..." }
```

### WebSocket Events

```
Connect:
- Event: joinConversation
  Payload: { "bookingId": 1 }

Send Message:
- Event: sendMessage
  Payload: { "bookingId": 1, "receiverId": 2, "content": "..." }

Receive:
- Event: message
  Data: { "id": ..., "content": "...", "senderId": 1, ... }
- Event: messageError
  Data: { "message": "Error..." }
```

---

## 10. Admin Module (`/api/admin`) - Admin Only

### Users Management

```
GET /api/admin/users?role=provider
GET /api/admin/users/1
PATCH /api/admin/users/1
Body: { "name": "Updated Name", "role": "admin" }
```

### Services Management

```
GET /api/admin/services?category=plumbing&isActive=true
PATCH /api/admin/services/1
Body: { "isActive": false }
```

### Bookings View

```
GET /api/admin/bookings?status=COMPLETED&clientId=1
```

### Payments View

```
GET /api/admin/payments?status=HELD&bookingId=1
```

### Disputes Resolution

```
GET /api/admin/disputes?status=OPEN
PATCH /api/admin/disputes/1/resolve
Body: { "resolution": "Refund issued to client" }
```

---

## Error Responses

All errors follow this format:

```json
{
  "success": false,
  "message": "Error description",
  "stack": "..." // only in development
}
```

Standard HTTP Status Codes:

- `200` – Success
- `201` – Created
- `400` – Bad Request / Validation Error
- `401` – Unauthorized (missing token)
- `403` – Forbidden (insufficient permissions)
- `404` – Not Found
- `500` – Server Error

---

## Testing with Postman

1. Send OTP to `+1234567890` (mock OTP: `123456`)
2. Get JWT token from verify-otp
3. Set token in Authorization header for all protected endpoints
4. Create service, then booking, track payment lifecycle
5. Test real-time chat via WebSocket with Socket.IO

---

## Environment Variables

```env
PORT=3000
JWT_SECRET=your_secret_key
DB_HOST=localhost
DB_PORT=5432
DB_NAME=service_marketplace
DB_USER=user
DB_PASS=password
REDIS_URL=redis://localhost:6379
MONGODB_URI=mongodb://localhost:27017/service_chat
STRIPE_SECRET_KEY=sk_test_...
FIREBASE_SERVER_KEY=your_firebase_key
NODE_ENV=development
```
