require('dotenv').config();
const express = require('express');
const cors = require('cors');
const { errorHandler } = require('./common/middleware/errorHandler');
const app = express();

// Middleware
app.use(cors());
app.use(express.json());

// Routes
app.use('/api/auth', require('./modules/auth/routes/authRoutes'));
app.use('/api/services', require('./modules/services/routes/serviceRoutes'));
app.use('/api/service-requests', require('./modules/service-requests/routes/serviceRequestRoutes'));
app.use('/api/bookings', require('./modules/bookings/routes/bookingRoutes'));
app.use('/api/payments', require('./modules/payments/routes/paymentRoutes'));
app.use('/api/disputes', require('./modules/disputes/routes/disputeRoutes'));
app.use('/api/notifications', require('./modules/notifications/routes/notificationRoutes'));
app.use('/api/admin', require('./modules/admin/routes/adminRoutes'));
app.use('/api/chat', require('./modules/chat/routes/chatRoutes'));

// Default route
app.get('/', (req, res) => res.send('Service Marketplace API'));

// Error handler
app.use(errorHandler);

module.exports = app;