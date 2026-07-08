require('dotenv').config();
const http = require('http');
const app = require('./app');
const { connectMongo } = require('./common/mongodb');
const { verifyToken } = require('./common/utils/jwt');
const { Server } = require('socket.io');
const { createAdapter } = require('@socket.io/redis-adapter');
const { createClient } = require('redis');
const { saveMessage } = require('./modules/chat/services/chatService');

const server = http.createServer(app);
const io = new Server(server, {
  cors: {
    origin: '*',
    methods: ['GET', 'POST', 'PATCH', 'DELETE'],
  },
});

const initializeSocketAdapter = async () => {
  if (!process.env.REDIS_URL) {
    console.warn('REDIS_URL not provided. Socket adapter disabled.');
    return;
  }

  try {
    const pubClient = createClient({ url: process.env.REDIS_URL });
    const subClient = pubClient.duplicate();

    await Promise.all([pubClient.connect(), subClient.connect()]);
    io.adapter(createAdapter(pubClient, subClient));
    console.log('Socket.IO Redis adapter enabled');
  } catch (error) {
    console.warn('Redis adapter failed to initialize. Socket adapter disabled.', error);
  }
};

io.use((socket, next) => {
  const tokenFromAuth = socket.handshake.auth?.token;
  const authHeader = socket.handshake.headers?.authorization;
  const token = tokenFromAuth || (typeof authHeader === 'string' ? authHeader.replace('Bearer ', '') : null);

  if (!token) return next(new Error('Authentication error'));

  try {
    socket.user = verifyToken(token);
    next();
  } catch (error) {
    next(new Error('Authentication error'));
  }
});

io.on('connection', (socket) => {
  console.log('Socket connected:', socket.id, 'user:', socket.user?.id);

  socket.on('joinConversation', ({ bookingId }) => {
    if (!bookingId) return;
    const room = `booking-${bookingId}`;
    socket.join(room);
    socket.emit('joinedConversation', { bookingId, room });
  });

  socket.on('sendMessage', async ({ bookingId, receiverId, content, metadata }) => {
    try {
      if (!bookingId || !receiverId || !content) {
        throw new Error('bookingId, receiverId, and content are required');
      }

      const conversationId = `booking-${bookingId}`;
      const message = await saveMessage({
        conversationId,
        bookingId: Number(bookingId),
        senderId: socket.user.id,
        receiverId: Number(receiverId),
        content,
        metadata,
      });

      io.to(conversationId).emit('message', message);
    } catch (error) {
      socket.emit('messageError', { message: error.message });
    }
  });

  socket.on('disconnect', () => {
    console.log('Socket disconnected:', socket.id);
  });
});

const startServer = async () => {
  try {
    if (process.env.MONGODB_URI) {
      try {
        await connectMongo();
      } catch (mongoError) {
        console.warn('MongoDB connection failed. Chat features will be unavailable.', mongoError);
      }
    } else {
      console.warn('MONGODB_URI not provided. Skipping MongoDB connection.');
    }

    await initializeSocketAdapter();

    let port = Number(process.env.PORT || 3000);
    const maxPort = port + 10;

    const tryPort = (currentPort) => {
      return new Promise((resolve, reject) => {
        const listener = server.listen(currentPort, () => {
          console.log(`Server running on port ${currentPort}`);
          resolve(currentPort);
        });

        listener.on('error', (error) => {
          if (error.code === 'EADDRINUSE') {
            if (currentPort < maxPort) {
              console.warn(`Port ${currentPort} is in use. Trying port ${currentPort + 1}...`);
              resolve(tryPort(currentPort + 1));
            } else {
              reject(new Error(`Unable to start server: all ports ${port}-${maxPort} are in use.`));
            }
          } else {
            reject(error);
          }
        });
      });
    };

    await tryPort(port);
  } catch (error) {
    console.error('Failed to start server', error);
    process.exit(1);
  }
};

startServer();