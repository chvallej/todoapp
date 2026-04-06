# Real-time Communication Architecture

## Overview

The todo list application uses Socket.IO for real-time bidirectional communication between clients and the server. This enables instant updates when todos are created, modified, or deleted by any user, providing a seamless collaborative experience.

---

## Socket.IO Architecture

### Connection Flow

```
┌─────────────┐                                    ┌─────────────┐
│   Client    │                                    │   Server    │
│  (Browser)  │                                    │  (Node.js)  │
└──────┬──────┘                                    └──────┬──────┘
       │                                                  │
       │  1. Connect with JWT token                      │
       ├─────────────────────────────────────────────────>│
       │                                                  │
       │  2. Validate token & authenticate                │
       │                                                  ├────┐
       │                                                  │    │ Verify JWT
       │                                                  │<───┘
       │                                                  │
       │  3. Join user-specific room                      │
       │                                                  ├────┐
       │                                                  │    │ socket.join('user:123')
       │                                                  │<───┘
       │                                                  │
       │  4. Connection confirmed                         │
       │<─────────────────────────────────────────────────┤
       │     { userId, username, socketId }               │
       │                                                  │
       │  5. Subscribe to todo events                     │
       │                                                  │
       │  6. Ready for real-time updates                  │
       │<────────────────────────────────────────────────>│
       │                                                  │
```

---

## Room Architecture

### Room Types

**1. User Rooms**
```
room:user:{userId}
```
- Purpose: User-specific updates
- Joined by: User's own socket connections
- Used for: Personal todos, notifications, preferences

**2. Todo Rooms**
```
room:todo:{todoId}
```
- Purpose: Todo-specific updates
- Joined by: Todo owner and shared users
- Used for: Comments, real-time editing, collaboration

**3. Category Rooms**
```
room:category:{categoryId}
```
- Purpose: Category-specific updates
- Joined by: Category owner
- Used for: Category changes affecting todos

### Room Membership

```typescript
// When user connects
socket.join(`user:${userId}`);

// When user views a shared todo
socket.join(`todo:${todoId}`);

// When user filters by category
socket.join(`category:${categoryId}`);

// When user leaves todo detail page
socket.leave(`todo:${todoId}`);
```

---

## Event Flow Diagrams

### Todo Creation Flow

```
Client A (Owner)          Server              Redis           Database
     │                      │                   │                 │
     │  emit('todo:create') │                   │                 │
     ├─────────────────────>│                   │                 │
     │                      │                   │                 │
     │                      │  Validate data    │                 │
     │                      ├──────┐            │                 │
     │                      │<─────┘            │                 │
     │                      │                   │                 │
     │                      │  Save todo        │                 │
     │                      ├───────────────────┼────────────────>│
     │                      │                   │                 │
     │                      │  Todo created     │                 │
     │                      │<──────────────────┼─────────────────┤
     │                      │                   │                 │
     │                      │  Invalidate cache │                 │
     │                      ├──────────────────>│                 │
     │                      │                   │                 │
     │  todo:created event  │                   │                 │
     │<─────────────────────┤                   │                 │
     │  { id, title, ... }  │                   │                 │
     │                      │                   │                 │
     │                      │  Broadcast to     │                 │
     │                      │  room:user:{id}   │                 │
     │                      ├──────────────────>│                 │
     │                      │                   │                 │

Client B (same user, different tab/device)
     │                      │                   │                 │
     │  todo:created event  │                   │                 │
     │<─────────────────────┤                   │                 │
     │  { id, title, ... }  │                   │                 │
     │                      │                   │                 │
     │  Update UI          │                   │                 │
     │  (add to list)       │                   │                 │
     │                      │                   │                 │
```

### Todo Update Flow (with Sharing)

```
Client A (Owner)          Server              Client B (Shared)    Client C (Shared)
     │                      │                        │                    │
     │  emit('todo:update') │                        │                    │
     ├─────────────────────>│                        │                    │
     │  { id, changes }     │                        │                    │
     │                      │                        │                    │
     │                      │  Check permissions     │                    │
     │                      ├──────┐                 │                    │
     │                      │<─────┘                 │                    │
     │                      │                        │                    │
     │                      │  Update database       │                    │
     │                      ├──────┐                 │                    │
     │                      │<─────┘                 │                    │
     │                      │                        │                    │
     │  todo:updated        │                        │                    │
     │<─────────────────────┤                        │                    │
     │                      │                        │                    │
     │                      │  Emit to owner         │                    │
     │                      │  room:user:{ownerId}   │                    │
     │                      │                        │                    │
     │                      │  Emit to shared users  │                    │
     │                      ├───────────────────────>│                    │
     │                      │  todo:updated          │                    │
     │                      │                        │                    │
     │                      ├────────────────────────┼───────────────────>│
     │                      │  todo:updated          │                    │
     │                      │                        │                    │
     │                      │                        │  Update UI         │
     │                      │                        │  (live update)     │
     │                      │                        │                    │
     │                      │                        │                    │  Update UI
     │                      │                        │                    │  (live update)
```

### Typing Indicator Flow

```
User A                    Server                  User B (viewing same todo)
  │                         │                              │
  │  Start typing          │                              │
  │  in comment box        │                              │
  │                         │                              │
  │  emit('typing:start')   │                              │
  ├────────────────────────>│                              │
  │  { todoId }             │                              │
  │                         │                              │
  │                         │  Broadcast to                │
  │                         │  room:todo:{todoId}          │
  │                         │  (except sender)             │
  │                         ├─────────────────────────────>│
  │                         │  typing event                │
  │                         │  { user, isTyping: true }    │
  │                         │                              │
  │                         │                              │  Show indicator
  │                         │                              │  "User A is typing..."
  │                         │                              │
  │  Stop typing            │                              │
  │  (3s timeout)           │                              │
  │                         │                              │
  │  emit('typing:stop')    │                              │
  ├────────────────────────>│                              │
  │  { todoId }             │                              │
  │                         │                              │
  │                         │  Broadcast                   │
  │                         ├─────────────────────────────>│
  │                         │  typing event                │
  │                         │  { user, isTyping: false }   │
  │                         │                              │
  │                         │                              │  Hide indicator
  │                         │                              │
```

### Comment Creation Flow

```
User A                    Server                  User B (shared)         Database
  │                         │                              │                 │
  │  Type comment           │                              │                 │
  │  Click "Post"           │                              │                 │
  │                         │                              │                 │
  │  emit('comment:create') │                              │                 │
  ├────────────────────────>│                              │                 │
  │  { todoId, content }    │                              │                 │
  │                         │                              │                 │
  │                         │  Validate & save             │                 │
  │                         ├──────────────────────────────┼────────────────>│
  │                         │                              │                 │
  │                         │  Comment created             │                 │
  │                         │<─────────────────────────────┼─────────────────┤
  │                         │                              │                 │
  │  comment:created        │                              │                 │
  │<────────────────────────┤                              │                 │
  │  { id, content, user }  │                              │                 │
  │                         │                              │                 │
  │  Show comment in UI     │                              │                 │
  │                         │                              │                 │
  │                         │  Broadcast to todo room      │                 │
  │                         ├─────────────────────────────>│                 │
  │                         │  comment:created             │                 │
  │                         │                              │                 │
  │                         │                              │  Show comment   │
  │                         │                              │  (real-time)    │
  │                         │                              │                 │
```

---

## Event Types

### Client → Server Events

#### Authentication
```typescript
socket.emit('authenticate', { token: string });
```

#### Todo Events
```typescript
socket.emit('todo:create', {
  title: string;
  description?: string;
  priority: 'low' | 'medium' | 'high' | 'urgent';
  dueDate?: string;
  categoryId?: string;
  tags?: string[];
});

socket.emit('todo:update', {
  todoId: string;
  changes: Partial<Todo>;
});

socket.emit('todo:delete', {
  todoId: string;
});

socket.emit('todo:toggle', {
  todoId: string;
});
```

#### Comment Events
```typescript
socket.emit('comment:create', {
  todoId: string;
  content: string;
  parentCommentId?: string;
});

socket.emit('comment:update', {
  commentId: string;
  content: string;
});

socket.emit('comment:delete', {
  commentId: string;
});
```

#### Typing Indicators
```typescript
socket.emit('typing:start', {
  todoId: string;
});

socket.emit('typing:stop', {
  todoId: string;
});
```

#### Presence
```typescript
socket.emit('presence:join', {
  todoId: string;
});

socket.emit('presence:leave', {
  todoId: string;
});
```

### Server → Client Events

#### Authentication
```typescript
socket.on('authenticated', (data: {
  userId: string;
  username: string;
}));

socket.on('unauthorized', (error: {
  message: string;
}));
```

#### Todo Events
```typescript
socket.on('todo:created', (todo: Todo));

socket.on('todo:updated', (todo: Todo));

socket.on('todo:deleted', (data: {
  todoId: string;
}));

socket.on('todo:toggled', (data: {
  todoId: string;
  isCompleted: boolean;
  completedAt: string | null;
}));
```

#### Comment Events
```typescript
socket.on('comment:created', (comment: Comment));

socket.on('comment:updated', (comment: Comment));

socket.on('comment:deleted', (data: {
  commentId: string;
}));
```

#### Typing Indicators
```typescript
socket.on('typing', (data: {
  todoId: string;
  userId: string;
  username: string;
  isTyping: boolean;
}));
```

#### Presence
```typescript
socket.on('user:online', (data: {
  userId: string;
  username: string;
}));

socket.on('user:offline', (data: {
  userId: string;
  username: string;
}));

socket.on('presence:updated', (data: {
  todoId: string;
  activeUsers: Array<{
    userId: string;
    username: string;
  }>;
}));
```

#### Errors
```typescript
socket.on('error', (error: {
  code: string;
  message: string;
  details?: any;
}));
```

---

## Scalability with Redis Adapter

### Multi-Instance Architecture

```
┌─────────────┐      ┌─────────────┐      ┌─────────────┐
│  Client A   │      │  Client B   │      │  Client C   │
└──────┬──────┘      └──────┬──────┘      └──────┬──────┘
       │                    │                    │
       │                    │                    │
       ▼                    ▼                    ▼
┌─────────────────────────────────────────────────────────┐
│              Load Balancer (NGINX)                      │
└─────────────────────────────────────────────────────────┘
       │                    │                    │
       ▼                    ▼                    ▼
┌──────────────┐    ┌──────────────┐    ┌──────────────┐
│ Server       │    │ Server       │    │ Server       │
│ Instance 1   │    │ Instance 2   │    │ Instance 3   │
│              │    │              │    │              │
│ Socket.IO    │    │ Socket.IO    │    │ Socket.IO    │
└──────┬───────┘    └──────┬───────┘    └──────┬───────┘
       │                   │                    │
       └───────────────────┼────────────────────┘
                           │
                           ▼
                  ┌─────────────────┐
                  │  Redis Adapter   │
                  │  (Pub/Sub)       │
                  └─────────────────┘
```

### Redis Pub/Sub Channels

```
socket.io#/#                    - General broadcast
socket.io#/user:123#            - User-specific room
socket.io#/todo:456#            - Todo-specific room
socket.io#/category:789#        - Category-specific room
```

---

## Connection Management

### Connection Lifecycle

```typescript
// Server-side
io.on('connection', (socket) => {
  const userId = socket.data.user.id;
  
  // 1. Join user room
  socket.join(`user:${userId}`);
  
  // 2. Track online status
  await redisClient.sadd('online_users', userId);
  await redisClient.sadd(`user:${userId}:sockets`, socket.id);
  
  // 3. Broadcast online status
  io.emit('user:online', {
    userId,
    username: socket.data.user.username
  });
  
  // 4. Handle disconnection
  socket.on('disconnect', async () => {
    // Remove socket from user's socket set
    await redisClient.srem(`user:${userId}:sockets`, socket.id);
    
    // Check if user has other active sockets
    const socketCount = await redisClient.scard(`user:${userId}:sockets`);
    
    if (socketCount === 0) {
      // User is offline
      await redisClient.srem('online_users', userId);
      
      io.emit('user:offline', {
        userId,
        username: socket.data.user.username
      });
    }
  });
});
```

### Reconnection Strategy (Client)

```typescript
// Client-side
const socket = io(API_URL, {
  auth: { token: accessToken },
  reconnection: true,
  reconnectionDelay: 1000,
  reconnectionDelayMax: 5000,
  reconnectionAttempts: 5,
  transports: ['websocket', 'polling']
});

socket.on('connect', () => {
  console.log('Connected to server');
});

socket.on('disconnect', (reason) => {
  if (reason === 'io server disconnect') {
    // Server disconnected, try to reconnect
    socket.connect();
  }
  // else the socket will automatically try to reconnect
});

socket.on('connect_error', (error) => {
  if (error.message === 'Authentication error') {
    // Refresh token and reconnect
    refreshAuthToken().then(newToken => {
      socket.auth.token = newToken;
      socket.connect();
    });
  }
});
```

---

## Performance Optimization

### Event Throttling

```typescript
// Client-side: Throttle typing indicators
import { throttle } from 'lodash';

const emitTypingStart = throttle((todoId: string) => {
  socket.emit('typing:start', { todoId });
}, 1000);

const handleInputChange = (e: React.ChangeEvent<HTMLInputElement>) => {
  setComment(e.target.value);
  emitTypingStart(todoId);
};
```

### Event Batching

```typescript
// Server-side: Batch multiple updates
const batchedUpdates = new Map();

const scheduleBatchSend = debounce(() => {
  batchedUpdates.forEach((updates, roomId) => {
    io.to(roomId).emit('todos:bulk_updated', updates);
  });
  batchedUpdates.clear();
}, 100);

const addToBatch = (roomId: string, update: any) => {
  if (!batchedUpdates.has(roomId)) {
    batchedUpdates.set(roomId, []);
  }
  batchedUpdates.get(roomId).push(update);
  scheduleBatchSend();
};
```

### Binary Protocol

```typescript
// Enable binary support for file uploads
socket.emit('attachment:upload', {
  todoId: 'uuid',
  file: binaryData // ArrayBuffer or Blob
});
```

---

## Security Considerations

### Authentication

```typescript
// Verify JWT on connection
io.use(async (socket, next) => {
  try {
    const token = socket.handshake.auth.token;
    const decoded = jwt.verify(token, JWT_SECRET);
    socket.data.user = decoded;
    next();
  } catch (error) {
    next(new Error('Authentication error'));
  }
});
```

### Authorization

```typescript
// Check permissions before emitting
socket.on('todo:update', async (data) => {
  const hasPermission = await checkEditPermission(
    socket.data.user.id,
    data.todoId
  );
  
  if (!hasPermission) {
    socket.emit('error', {
      code: 'FORBIDDEN',
      message: 'No permission to update this todo'
    });
    return;
  }
  
  // Process update...
});
```

### Rate Limiting

```typescript
// Limit events per user
const rateLimiter = new Map();

socket.on('comment:create', async (data) => {
  const userId = socket.data.user.id;
  const key = `${userId}:comment:create`;
  
  const count = rateLimiter.get(key) || 0;
  
  if (count >= 10) {
    socket.emit('error', {
      code: 'RATE_LIMIT',
      message: 'Too many comments, please slow down'
    });
    return;
  }
  
  rateLimiter.set(key, count + 1);
  setTimeout(() => rateLimiter.delete(key), 60000);
  
  // Process comment...
});
```

---

## Monitoring & Debugging

### Event Logging

```typescript
// Log all events for debugging
socket.onAny((eventName, ...args) => {
  logger.debug('Socket event', {
    event: eventName,
    userId: socket.data.user?.id,
    socketId: socket.id,
    data: args
  });
});
```

### Metrics Collection

```typescript
// Track active connections
const activeConnections = new prometheus.Gauge({
  name: 'websocket_active_connections',
  help: 'Number of active WebSocket connections'
});

io.on('connection', (socket) => {
  activeConnections.inc();
  
  socket.on('disconnect', () => {
    activeConnections.dec();
  });
});

// Track event counts
const eventCounter = new prometheus.Counter({
  name: 'websocket_events_total',
  help: 'Total number of WebSocket events',
  labelNames: ['event_type']
});

socket.on('todo:create', (data) => {
  eventCounter.inc({ event_type: 'todo:create' });
  // Process event...
});
```

---

This real-time communication architecture ensures reliable, scalable, and performant WebSocket communication for the todo list application.
