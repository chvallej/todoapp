# Todo List Application - System Architecture

## Table of Contents
1. [Overview](#overview)
2. [System Architecture Diagram](#system-architecture-diagram)
3. [Frontend Architecture](#frontend-architecture)
4. [Backend Architecture](#backend-architecture)
5. [Database Schema](#database-schema)
6. [Real-time Communication Flow](#real-time-communication-flow)
7. [Authentication & Authorization](#authentication--authorization)
8. [API Design](#api-design)
9. [Deployment Architecture](#deployment-architecture)
10. [Security Considerations](#security-considerations)
11. [Performance & Scalability](#performance--scalability)

---

## Overview

This document describes the architecture for a modern, scalable todo list application with real-time collaboration capabilities, user authentication, and a responsive user interface.

### Technology Stack

**Frontend:**
- React 18+ with TypeScript
- State Management: Redux Toolkit + RTK Query
- UI Framework: Tailwind CSS + shadcn/ui
- Real-time: Socket.IO Client
- Build Tool: Vite
- Testing: Vitest + React Testing Library

**Backend:**
- Node.js with Express.js
- TypeScript
- Real-time: Socket.IO
- Authentication: JWT + Passport.js
- Validation: Zod
- Testing: Jest + Supertest

**Database:**
- Primary: PostgreSQL (relational data)
- Cache: Redis (sessions, real-time events)
- Optional: MongoDB (activity logs, audit trails)

**Infrastructure:**
- Containerization: Docker
- Orchestration: Kubernetes (production)
- CI/CD: GitHub Actions
- Monitoring: Prometheus + Grafana
- Logging: Winston + ELK Stack

---

## System Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                         Client Layer                             │
├─────────────────────────────────────────────────────────────────┤
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │ Web Browser  │  │ Mobile Web   │  │ PWA          │          │
│  │ (React App)  │  │ (Responsive) │  │ (Offline)    │          │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘          │
│         │                 │                  │                   │
│         └─────────────────┴──────────────────┘                   │
│                           │                                      │
└───────────────────────────┼──────────────────────────────────────┘
                            │
                ┌───────────┴───────────┐
                │                       │
    ┌───────────▼──────────┐ ┌─────────▼──────────┐
    │   HTTPS/REST API     │ │   WebSocket        │
    │   (Port 443/3000)    │ │   (Socket.IO)      │
    └───────────┬──────────┘ └─────────┬──────────┘
                │                      │
┌───────────────┴──────────────────────┴───────────────────────────┐
│                      Application Layer                            │
├───────────────────────────────────────────────────────────────────┤
│  ┌──────────────────────────────────────────────────────────┐   │
│  │              API Gateway / Load Balancer                  │   │
│  │              (NGINX or AWS ALB)                           │   │
│  └─────────────────────────┬────────────────────────────────┘   │
│                            │                                      │
│  ┌─────────────────────────┴────────────────────────────────┐   │
│  │              Express.js Application Servers               │   │
│  │              (Horizontally Scalable)                      │   │
│  ├───────────────────────────────────────────────────────────┤   │
│  │  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐   │   │
│  │  │Auth      │ │Todo      │ │User      │ │WS        │   │   │
│  │  │Service   │ │Service   │ │Service   │ │Handler   │   │   │
│  │  └──────────┘ └──────────┘ └──────────┘ └──────────┘   │   │
│  └─────────────────────────┬────────────────────────────────┘   │
│                            │                                      │
└────────────────────────────┼──────────────────────────────────────┘
                             │
        ┌────────────────────┼────────────────────┐
        │                    │                    │
┌───────▼────────┐  ┌───────▼────────┐  ┌───────▼────────┐
│   PostgreSQL   │  │     Redis      │  │   MongoDB      │
│   (Primary DB) │  │   (Cache &     │  │  (Audit Logs)  │
│                │  │    Sessions)   │  │   (Optional)   │
└────────────────┘  └────────────────┘  └────────────────┘
```

---

## Frontend Architecture

### Component Structure

```
src/
├── app/
│   ├── store.ts                 # Redux store configuration
│   └── hooks.ts                 # Typed Redux hooks
├── components/
│   ├── common/                  # Shared UI components
│   │   ├── Button/
│   │   ├── Input/
│   │   ├── Modal/
│   │   └── Loading/
│   ├── layout/
│   │   ├── Header/
│   │   ├── Sidebar/
│   │   └── Footer/
│   └── todos/
│       ├── TodoList/
│       ├── TodoItem/
│       ├── TodoForm/
│       ├── TodoFilters/
│       └── TodoStats/
├── features/
│   ├── auth/
│   │   ├── authSlice.ts        # Auth state management
│   │   ├── authAPI.ts          # Auth API endpoints
│   │   ├── Login.tsx
│   │   ├── Register.tsx
│   │   └── ProtectedRoute.tsx
│   ├── todos/
│   │   ├── todosSlice.ts       # Todos state management
│   │   ├── todosAPI.ts         # Todos API endpoints
│   │   └── todosThunks.ts
│   └── users/
│       ├── usersSlice.ts
│       └── usersAPI.ts
├── services/
│   ├── api.ts                  # Axios instance configuration
│   ├── socket.ts               # Socket.IO client setup
│   └── storage.ts              # LocalStorage utilities
├── hooks/
│   ├── useAuth.ts
│   ├── useTodos.ts
│   ├── useWebSocket.ts
│   └── useLocalStorage.ts
├── types/
│   ├── todo.types.ts
│   ├── user.types.ts
│   └── api.types.ts
├── utils/
│   ├── validators.ts
│   ├── formatters.ts
│   └── constants.ts
└── App.tsx

```

### State Management Strategy

**Redux Toolkit Slices:**
- `authSlice`: User authentication state, JWT tokens
- `todosSlice`: Todo items, filters, sorting, pagination
- `usersSlice`: User profile, preferences
- `uiSlice`: UI state (modals, notifications, theme)

**RTK Query APIs:**
- `authAPI`: Login, register, refresh token, logout
- `todosAPI`: CRUD operations for todos
- `usersAPI`: User profile management

**Local State:**
- Form inputs (controlled components)
- UI animations and transitions
- Temporary UI states

### Real-time Updates (Frontend)

Socket.IO listeners in React components:
```typescript
// Example hook for real-time todo updates
useEffect(() => {
  socket.on('todo:created', (todo) => {
    dispatch(addTodo(todo));
  });
  
  socket.on('todo:updated', (todo) => {
    dispatch(updateTodo(todo));
  });
  
  socket.on('todo:deleted', (todoId) => {
    dispatch(removeTodo(todoId));
  });
  
  return () => {
    socket.off('todo:created');
    socket.off('todo:updated');
    socket.off('todo:deleted');
  };
}, [dispatch]);
```

---

## Backend Architecture

### Project Structure

```
server/
├── src/
│   ├── config/
│   │   ├── database.ts          # Database connection
│   │   ├── redis.ts             # Redis configuration
│   │   ├── passport.ts          # Passport strategies
│   │   └── socket.ts            # Socket.IO setup
│   ├── controllers/
│   │   ├── auth.controller.ts
│   │   ├── todo.controller.ts
│   │   └── user.controller.ts
│   ├── models/
│   │   ├── User.model.ts        # User entity
│   │   ├── Todo.model.ts        # Todo entity
│   │   ├── Category.model.ts    # Category entity
│   │   └── Tag.model.ts         # Tag entity
│   ├── repositories/
│   │   ├── user.repository.ts
│   │   ├── todo.repository.ts
│   │   └── base.repository.ts
│   ├── services/
│   │   ├── auth.service.ts      # Business logic for auth
│   │   ├── todo.service.ts      # Business logic for todos
│   │   ├── email.service.ts     # Email notifications
│   │   └── cache.service.ts     # Redis caching
│   ├── middlewares/
│   │   ├── auth.middleware.ts   # JWT verification
│   │   ├── validation.middleware.ts
│   │   ├── error.middleware.ts
│   │   └── rateLimit.middleware.ts
│   ├── routes/
│   │   ├── auth.routes.ts
│   │   ├── todo.routes.ts
│   │   ├── user.routes.ts
│   │   └── index.ts
│   ├── socket/
│   │   ├── handlers/
│   │   │   ├── todo.handler.ts
│   │   │   └── user.handler.ts
│   │   └── middlewares/
│   │       └── auth.middleware.ts
│   ├── validators/
│   │   ├── auth.validator.ts    # Zod schemas
│   │   ├── todo.validator.ts
│   │   └── user.validator.ts
│   ├── utils/
│   │   ├── jwt.ts
│   │   ├── bcrypt.ts
│   │   ├── logger.ts
│   │   └── errors.ts
│   ├── types/
│   │   ├── express.d.ts         # Express type extensions
│   │   └── socket.d.ts
│   ├── app.ts                   # Express app setup
│   └── server.ts                # Server entry point
├── tests/
│   ├── unit/
│   ├── integration/
│   └── e2e/
└── package.json
```

### Architectural Patterns

**Layered Architecture:**
1. **Routes Layer**: HTTP endpoint definitions
2. **Controller Layer**: Request/response handling
3. **Service Layer**: Business logic
4. **Repository Layer**: Data access abstraction
5. **Model Layer**: Data entities and ORM

**Key Principles:**
- Dependency Injection for testability
- Repository pattern for data access
- Service layer for business logic isolation
- Middleware for cross-cutting concerns
- Error handling at application level

### Service Architecture

**Auth Service:**
```typescript
class AuthService {
  async register(data: RegisterDTO): Promise<UserResponse>
  async login(credentials: LoginDTO): Promise<AuthResponse>
  async refreshToken(token: string): Promise<AuthResponse>
  async logout(userId: string): Promise<void>
  async verifyEmail(token: string): Promise<void>
  async resetPassword(email: string): Promise<void>
}
```

**Todo Service:**
```typescript
class TodoService {
  async createTodo(userId: string, data: CreateTodoDTO): Promise<Todo>
  async getTodos(userId: string, filters: TodoFilters): Promise<Todo[]>
  async getTodoById(userId: string, todoId: string): Promise<Todo>
  async updateTodo(userId: string, todoId: string, data: UpdateTodoDTO): Promise<Todo>
  async deleteTodo(userId: string, todoId: string): Promise<void>
  async toggleComplete(userId: string, todoId: string): Promise<Todo>
  async bulkUpdate(userId: string, todoIds: string[], data: Partial<Todo>): Promise<void>
}
```

---

## Database Schema

### PostgreSQL Schema

```sql
-- Users Table
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) UNIQUE NOT NULL,
  username VARCHAR(100) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  full_name VARCHAR(255),
  avatar_url VARCHAR(500),
  email_verified BOOLEAN DEFAULT FALSE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  last_login_at TIMESTAMP
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_username ON users(username);

-- Categories Table
CREATE TABLE categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name VARCHAR(100) NOT NULL,
  color VARCHAR(7) DEFAULT '#3B82F6',
  icon VARCHAR(50),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(user_id, name)
);

CREATE INDEX idx_categories_user_id ON categories(user_id);

-- Tags Table
CREATE TABLE tags (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name VARCHAR(50) NOT NULL,
  color VARCHAR(7) DEFAULT '#6B7280',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(user_id, name)
);

CREATE INDEX idx_tags_user_id ON tags(user_id);

-- Todos Table
CREATE TABLE todos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
  title VARCHAR(500) NOT NULL,
  description TEXT,
  status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'in_progress', 'completed', 'archived')),
  priority VARCHAR(10) DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
  due_date TIMESTAMP,
  completed_at TIMESTAMP,
  is_completed BOOLEAN DEFAULT FALSE,
  position INTEGER DEFAULT 0,
  reminder_at TIMESTAMP,
  recurrence_rule VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_todos_user_id ON todos(user_id);
CREATE INDEX idx_todos_category_id ON todos(category_id);
CREATE INDEX idx_todos_status ON todos(status);
CREATE INDEX idx_todos_due_date ON todos(due_date);
CREATE INDEX idx_todos_user_status ON todos(user_id, status);
CREATE INDEX idx_todos_user_completed ON todos(user_id, is_completed);

-- Todo Tags (Many-to-Many)
CREATE TABLE todo_tags (
  todo_id UUID NOT NULL REFERENCES todos(id) ON DELETE CASCADE,
  tag_id UUID NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
  PRIMARY KEY (todo_id, tag_id)
);

CREATE INDEX idx_todo_tags_todo_id ON todo_tags(todo_id);
CREATE INDEX idx_todo_tags_tag_id ON todo_tags(tag_id);

-- Subtasks Table
CREATE TABLE subtasks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  todo_id UUID NOT NULL REFERENCES todos(id) ON DELETE CASCADE,
  title VARCHAR(500) NOT NULL,
  is_completed BOOLEAN DEFAULT FALSE,
  position INTEGER DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_subtasks_todo_id ON subtasks(todo_id);

-- Attachments Table
CREATE TABLE attachments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  todo_id UUID NOT NULL REFERENCES todos(id) ON DELETE CASCADE,
  file_name VARCHAR(255) NOT NULL,
  file_url VARCHAR(500) NOT NULL,
  file_size INTEGER,
  file_type VARCHAR(100),
  uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_attachments_todo_id ON attachments(todo_id);

-- Comments Table (for collaboration)
CREATE TABLE comments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  todo_id UUID NOT NULL REFERENCES todos(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_comments_todo_id ON comments(todo_id);
CREATE INDEX idx_comments_user_id ON comments(user_id);

-- Shared Todos (for collaboration)
CREATE TABLE shared_todos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  todo_id UUID NOT NULL REFERENCES todos(id) ON DELETE CASCADE,
  shared_with_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  permission VARCHAR(10) DEFAULT 'view' CHECK (permission IN ('view', 'edit')),
  shared_by_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  shared_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(todo_id, shared_with_user_id)
);

CREATE INDEX idx_shared_todos_todo_id ON shared_todos(todo_id);
CREATE INDEX idx_shared_todos_shared_with ON shared_todos(shared_with_user_id);

-- Activity Log Table
CREATE TABLE activity_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  todo_id UUID REFERENCES todos(id) ON DELETE SET NULL,
  action VARCHAR(50) NOT NULL,
  entity_type VARCHAR(50),
  entity_id UUID,
  changes JSONB,
  ip_address VARCHAR(45),
  user_agent TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_activity_logs_user_id ON activity_logs(user_id);
CREATE INDEX idx_activity_logs_todo_id ON activity_logs(todo_id);
CREATE INDEX idx_activity_logs_created_at ON activity_logs(created_at);

-- User Preferences Table
CREATE TABLE user_preferences (
  user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  theme VARCHAR(10) DEFAULT 'light' CHECK (theme IN ('light', 'dark', 'auto')),
  language VARCHAR(10) DEFAULT 'en',
  timezone VARCHAR(50) DEFAULT 'UTC',
  date_format VARCHAR(20) DEFAULT 'MM/DD/YYYY',
  notifications_enabled BOOLEAN DEFAULT TRUE,
  email_notifications BOOLEAN DEFAULT TRUE,
  default_category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Refresh Tokens Table (for JWT rotation)
CREATE TABLE refresh_tokens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token_hash VARCHAR(255) NOT NULL,
  expires_at TIMESTAMP NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  revoked BOOLEAN DEFAULT FALSE
);

CREATE INDEX idx_refresh_tokens_user_id ON refresh_tokens(user_id);
CREATE INDEX idx_refresh_tokens_token_hash ON refresh_tokens(token_hash);
CREATE INDEX idx_refresh_tokens_expires_at ON refresh_tokens(expires_at);

-- Triggers for updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
   NEW.updated_at = CURRENT_TIMESTAMP;
   RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_categories_updated_at BEFORE UPDATE ON categories
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_todos_updated_at BEFORE UPDATE ON todos
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_subtasks_updated_at BEFORE UPDATE ON subtasks
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_comments_updated_at BEFORE UPDATE ON comments
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_user_preferences_updated_at BEFORE UPDATE ON user_preferences
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
```

### Redis Schema

**Session Storage:**
```
session:{userId} -> { userId, email, username, ... }
TTL: 24 hours
```

**Todo Cache:**
```
todos:{userId} -> [array of todo objects]
TTL: 5 minutes
```

**Real-time User Tracking:**
```
online_users -> Set of user IDs
user:{userId}:socket_ids -> Set of socket IDs
```

**Rate Limiting:**
```
rate_limit:{endpoint}:{userId/ip} -> count
TTL: 1 minute/hour depending on endpoint
```

---

## Real-time Communication Flow

### Socket.IO Architecture

**Connection Flow:**

```
1. Client connects with authentication token
   ↓
2. Server validates JWT token
   ↓
3. Server stores socket ID in Redis: user:{userId}:socket_ids
   ↓
4. Client joins rooms: room:user:{userId}
   ↓
5. Server broadcasts user online status
```

**Event Flows:**

**Todo Creation:**
```
Client                    Server                    Database/Cache
  |                         |                            |
  |--emit('todo:create')-->|                            |
  |                         |--validate & authenticate->|
  |                         |                            |
  |                         |--save todo--------------->|
  |                         |<-todo created-------------|
  |                         |                            |
  |                         |--cache invalidation------>|
  |                         |                            |
  |<--broadcast('todo:created')                         |
  |   to room:user:{userId}                             |
  |                         |                            |
  |                         |--emit to shared users---->|
  |                         |   (if todo is shared)     |
```

**Todo Update:**
```
Client                    Server                    Database/Cache
  |                         |                            |
  |--emit('todo:update')-->|                            |
  |                         |--validate & check perms-->|
  |                         |                            |
  |                         |--update todo------------->|
  |                         |<-updated------------------|
  |                         |                            |
  |                         |--invalidate cache-------->|
  |                         |                            |
  |<--broadcast('todo:updated')                         |
  |   to all connected clients                          |
  |   of todo owner + shared users                      |
```

### Socket.IO Events

**Client → Server:**
- `todo:create` - Create a new todo
- `todo:update` - Update a todo
- `todo:delete` - Delete a todo
- `todo:toggle` - Toggle completion status
- `comment:create` - Add a comment
- `typing:start` - User started typing (for comments)
- `typing:stop` - User stopped typing

**Server → Client:**
- `todo:created` - New todo created
- `todo:updated` - Todo updated
- `todo:deleted` - Todo deleted
- `comment:created` - New comment added
- `user:online` - User came online
- `user:offline` - User went offline
- `typing` - Someone is typing
- `error` - Error occurred

### Real-time Rooms

```typescript
// User-specific room
socket.join(`user:${userId}`);

// Todo-specific room (for shared todos)
socket.join(`todo:${todoId}`);

// Category-specific room
socket.join(`category:${categoryId}`);
```

---

## Authentication & Authorization

### JWT Strategy

**Token Types:**

1. **Access Token** (short-lived: 15 minutes)
   - Stored in memory (Redux state)
   - Used for API requests
   - Contains: userId, email, role

2. **Refresh Token** (long-lived: 7 days)
   - Stored in httpOnly cookie
   - Used to get new access tokens
   - Hashed in database

**Authentication Flow:**

```
1. User Login
   ↓
2. Server validates credentials
   ↓
3. Generate Access Token + Refresh Token
   ↓
4. Store Refresh Token hash in DB
   ↓
5. Send Access Token in response body
   ↓
6. Send Refresh Token in httpOnly cookie
   ↓
7. Client stores Access Token in Redux
```

**Token Refresh Flow:**

```
1. Access Token expires
   ↓
2. Client detects 401 error
   ↓
3. Automatic request to /auth/refresh
   ↓
4. Server validates Refresh Token from cookie
   ↓
5. Generate new Access Token
   ↓
6. Return new Access Token
   ↓
7. Retry original request with new token
```

### Authorization Middleware

```typescript
// Protect routes
router.get('/todos', authenticate, getTodos);

// Check ownership
router.put('/todos/:id', authenticate, checkTodoOwnership, updateTodo);

// Check shared access
router.get('/todos/:id', authenticate, checkTodoAccess, getTodoById);
```

---

## API Design

### RESTful Endpoints

**Authentication:**
```
POST   /api/v1/auth/register          - Register new user
POST   /api/v1/auth/login             - Login user
POST   /api/v1/auth/logout            - Logout user
POST   /api/v1/auth/refresh           - Refresh access token
POST   /api/v1/auth/verify-email      - Verify email address
POST   /api/v1/auth/forgot-password   - Request password reset
POST   /api/v1/auth/reset-password    - Reset password
```

**Users:**
```
GET    /api/v1/users/me               - Get current user profile
PUT    /api/v1/users/me               - Update current user profile
DELETE /api/v1/users/me               - Delete account
GET    /api/v1/users/me/preferences   - Get user preferences
PUT    /api/v1/users/me/preferences   - Update user preferences
PUT    /api/v1/users/me/password      - Change password
```

**Todos:**
```
GET    /api/v1/todos                  - Get all todos (with filters)
POST   /api/v1/todos                  - Create new todo
GET    /api/v1/todos/:id              - Get todo by ID
PUT    /api/v1/todos/:id              - Update todo
DELETE /api/v1/todos/:id              - Delete todo
PATCH  /api/v1/todos/:id/toggle       - Toggle completion status
POST   /api/v1/todos/bulk             - Bulk update todos
DELETE /api/v1/todos/bulk             - Bulk delete todos
```

**Query Parameters for GET /todos:**
```
?status=completed              - Filter by status
?priority=high                 - Filter by priority
?category=uuid                 - Filter by category
?tags=work,personal            - Filter by tags
?search=keyword                - Search in title/description
?sort=due_date                 - Sort field
?order=asc                     - Sort order
?page=1&limit=20               - Pagination
?due_before=2026-04-10         - Due before date
?due_after=2026-04-01          - Due after date
```

**Categories:**
```
GET    /api/v1/categories             - Get all categories
POST   /api/v1/categories             - Create category
PUT    /api/v1/categories/:id         - Update category
DELETE /api/v1/categories/:id         - Delete category
```

**Tags:**
```
GET    /api/v1/tags                   - Get all tags
POST   /api/v1/tags                   - Create tag
PUT    /api/v1/tags/:id               - Update tag
DELETE /api/v1/tags/:id               - Delete tag
```

**Subtasks:**
```
GET    /api/v1/todos/:todoId/subtasks           - Get subtasks
POST   /api/v1/todos/:todoId/subtasks           - Create subtask
PUT    /api/v1/todos/:todoId/subtasks/:id       - Update subtask
DELETE /api/v1/todos/:todoId/subtasks/:id       - Delete subtask
PATCH  /api/v1/todos/:todoId/subtasks/:id/toggle - Toggle subtask
```

**Comments:**
```
GET    /api/v1/todos/:todoId/comments           - Get comments
POST   /api/v1/todos/:todoId/comments           - Create comment
PUT    /api/v1/todos/:todoId/comments/:id       - Update comment
DELETE /api/v1/todos/:todoId/comments/:id       - Delete comment
```

**Sharing:**
```
GET    /api/v1/todos/:todoId/shares             - Get shared users
POST   /api/v1/todos/:todoId/shares             - Share todo
DELETE /api/v1/todos/:todoId/shares/:userId     - Revoke share
PUT    /api/v1/todos/:todoId/shares/:userId     - Update permissions
```

**Statistics:**
```
GET    /api/v1/stats/overview                   - Get overview stats
GET    /api/v1/stats/productivity               - Get productivity metrics
GET    /api/v1/stats/trends                     - Get trends over time
```

### API Response Format

**Success Response:**
```json
{
  "success": true,
  "data": {
    "id": "uuid",
    "title": "Complete project",
    ...
  },
  "meta": {
    "timestamp": "2026-04-06T12:00:00Z"
  }
}
```

**List Response with Pagination:**
```json
{
  "success": true,
  "data": [...],
  "pagination": {
    "page": 1,
    "limit": 20,
    "total": 150,
    "totalPages": 8,
    "hasNext": true,
    "hasPrev": false
  },
  "meta": {
    "timestamp": "2026-04-06T12:00:00Z"
  }
}
```

**Error Response:**
```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid input data",
    "details": [
      {
        "field": "title",
        "message": "Title is required"
      }
    ]
  },
  "meta": {
    "timestamp": "2026-04-06T12:00:00Z"
  }
}
```

---

## Deployment Architecture

### Development Environment

```
Docker Compose Stack:
- Frontend: Vite dev server (Port 5173)
- Backend: Node.js with nodemon (Port 3000)
- PostgreSQL: (Port 5432)
- Redis: (Port 6379)
- Adminer: Database UI (Port 8080)
```

### Production Environment

```
Kubernetes Cluster:

┌─────────────────────────────────────────────────────┐
│                    Ingress Controller                │
│              (NGINX/Traefik + Cert Manager)         │
└─────────────────┬───────────────────────────────────┘
                  │
        ┌─────────┴─────────┐
        │                   │
┌───────▼──────┐   ┌────────▼────────┐
│   Frontend   │   │     Backend     │
│   (3 pods)   │   │    (5 pods)     │
│   Static     │   │   Node.js       │
│   Files      │   │   + Socket.IO   │
└──────────────┘   └────────┬────────┘
                            │
                ┌───────────┴───────────┐
                │                       │
      ┌─────────▼─────────┐   ┌────────▼────────┐
      │   PostgreSQL      │   │     Redis       │
      │   (StatefulSet)   │   │  (StatefulSet)  │
      │   Primary +       │   │   Cluster       │
      │   Replica         │   │   (3 nodes)     │
      └───────────────────┘   └─────────────────┘
```

### Infrastructure as Code

```yaml
# Example Kubernetes Deployment
apiVersion: apps/v1
kind: Deployment
metadata:
  name: todo-backend
spec:
  replicas: 5
  selector:
    matchLabels:
      app: todo-backend
  template:
    metadata:
      labels:
        app: todo-backend
    spec:
      containers:
      - name: backend
        image: todo-app/backend:latest
        ports:
        - containerPort: 3000
        env:
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              name: db-credentials
              key: url
        - name: REDIS_URL
          valueFrom:
            secretKeyRef:
              name: redis-credentials
              key: url
        resources:
          limits:
            memory: "512Mi"
            cpu: "500m"
          requests:
            memory: "256Mi"
            cpu: "250m"
        livenessProbe:
          httpGet:
            path: /health
            port: 3000
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /ready
            port: 3000
          initialDelaySeconds: 10
          periodSeconds: 5
```

---

## Security Considerations

### Application Security

**Input Validation:**
- Zod schemas for all inputs
- SQL injection prevention via parameterized queries (TypeORM/Prisma)
- XSS prevention via input sanitization
- CSRF protection via tokens

**Authentication Security:**
- bcrypt for password hashing (salt rounds: 12)
- JWT with short expiration times
- Refresh token rotation
- HttpOnly, Secure, SameSite cookies
- Account lockout after failed login attempts

**API Security:**
- Rate limiting (100 requests/minute per user)
- CORS configuration for allowed origins
- Helmet.js for HTTP headers
- API versioning
- Request size limits

**Database Security:**
- Connection pooling with max connections
- Read replicas for scaling
- Encrypted connections (SSL/TLS)
- Row-level security policies
- Regular backups with encryption

**Infrastructure Security:**
- Environment variables for secrets
- Secrets management (Kubernetes Secrets/AWS Secrets Manager)
- Network policies in Kubernetes
- Regular security updates
- Container image scanning

### OWASP Top 10 Mitigation

1. **Injection**: Parameterized queries, input validation
2. **Broken Authentication**: JWT best practices, MFA support
3. **Sensitive Data Exposure**: HTTPS, encrypted DB connections
4. **XML External Entities**: JSON-only API
5. **Broken Access Control**: Authorization middleware
6. **Security Misconfiguration**: Security headers, default configs
7. **XSS**: Input sanitization, Content Security Policy
8. **Insecure Deserialization**: JSON schema validation
9. **Using Components with Known Vulnerabilities**: Regular updates
10. **Insufficient Logging**: Comprehensive audit logs

---

## Performance & Scalability

### Performance Optimization

**Frontend:**
- Code splitting and lazy loading
- Image optimization and lazy loading
- Service Worker for offline functionality
- Memoization of expensive computations
- Virtual scrolling for large lists
- Debouncing search inputs
- Optimistic updates for better UX

**Backend:**
- Database query optimization with indexes
- Redis caching for frequently accessed data
- Connection pooling
- Compression middleware (gzip/brotli)
- CDN for static assets
- Database query result caching
- Pagination for large datasets

**Database:**
- Indexed columns: user_id, status, due_date, created_at
- Materialized views for complex queries
- Partitioning for large tables (by date)
- Regular VACUUM and ANALYZE

### Scalability Strategy

**Horizontal Scaling:**
- Stateless backend servers
- Session data in Redis (shared)
- Socket.IO with Redis adapter for multi-instance support
- Database read replicas
- Load balancing across instances

**Vertical Scaling:**
- Increase server resources as needed
- Database server optimization
- Connection pool tuning

**Caching Strategy:**
```
Level 1: Browser cache (static assets)
Level 2: CDN cache (images, CSS, JS)
Level 3: Redis cache (session, todos)
Level 4: Database query cache
```

**Monitoring & Alerts:**
- Response time tracking
- Error rate monitoring
- Database query performance
- Memory and CPU usage
- Custom business metrics (todos created/day)

---

## Technology Decisions & Rationale

### Why PostgreSQL?
- ACID compliance for data integrity
- Rich query capabilities (JOINs, subqueries)
- JSON support for flexible data
- Strong ecosystem and community
- Excellent performance for read-heavy workloads

### Why Redis?
- In-memory performance for caching
- Pub/Sub for real-time features
- Session storage
- Rate limiting support
- Socket.IO adapter compatibility

### Why Socket.IO?
- Fallback mechanisms (WebSocket → polling)
- Room-based architecture
- Automatic reconnection
- Easy integration with Express
- Large community and stability

### Why React + TypeScript?
- Component-based architecture
- Strong typing for fewer runtime errors
- Large ecosystem of libraries
- Excellent developer experience
- Strong community support

### Why Redux Toolkit?
- Simplified Redux setup
- Built-in best practices
- RTK Query for data fetching
- DevTools for debugging
- Type-safe by default

---

## Future Enhancements

### Phase 1 (MVP) - Current Architecture
- User authentication
- CRUD operations for todos
- Basic real-time updates
- Categories and tags
- Responsive UI

### Phase 2 (Enhancement)
- Mobile apps (React Native)
- Rich text editor for descriptions
- File attachments
- Advanced search and filters
- Recurring todos
- Email notifications
- Calendar integration

### Phase 3 (Advanced)
- Team workspaces
- Todo templates
- Analytics and insights
- Export/import functionality
- Third-party integrations (Slack, Trello)
- AI-powered task suggestions
- Voice input support

### Phase 4 (Enterprise)
- Multi-tenancy
- Advanced permissions (roles & permissions)
- Audit logging and compliance
- Single Sign-On (SSO)
- Custom branding
- API for third-party integrations
- Webhook support

---

## Conclusion

This architecture provides a solid foundation for a production-ready todo list application with:

- **Scalability**: Horizontal scaling support with stateless servers
- **Performance**: Multi-level caching and optimized queries
- **Security**: Industry-standard authentication and authorization
- **Real-time**: WebSocket support for collaborative features
- **Maintainability**: Clean architecture with separation of concerns
- **Developer Experience**: TypeScript, modern tooling, comprehensive testing

The modular design allows for incremental feature additions while maintaining system stability and performance.
