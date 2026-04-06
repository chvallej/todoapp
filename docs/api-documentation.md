# Todo List Application - API Documentation

## Base URL

```
Development: http://localhost:3000/api/v1
Production: https://api.todoapp.com/api/v1
```

## Authentication

All protected endpoints require a JWT token in the Authorization header:

```
Authorization: Bearer <access_token>
```

## Response Format

### Success Response

```json
{
  "success": true,
  "data": { ... },
  "meta": {
    "timestamp": "2026-04-06T12:00:00Z"
  }
}
```

### Error Response

```json
{
  "success": false,
  "error": {
    "code": "ERROR_CODE",
    "message": "Human-readable error message",
    "details": []
  },
  "meta": {
    "timestamp": "2026-04-06T12:00:00Z"
  }
}
```

## API Endpoints

---

## Authentication

### Register User

**POST** `/auth/register`

Create a new user account.

**Request Body:**
```json
{
  "email": "user@example.com",
  "username": "johndoe",
  "password": "SecurePass123!",
  "full_name": "John Doe"
}
```

**Response:** `201 Created`
```json
{
  "success": true,
  "data": {
    "user": {
      "id": "uuid",
      "email": "user@example.com",
      "username": "johndoe",
      "full_name": "John Doe",
      "created_at": "2026-04-06T12:00:00Z"
    },
    "access_token": "eyJhbGc...",
    "expires_in": 900
  }
}
```

**Errors:**
- `400` - Validation error
- `409` - Email or username already exists

---

### Login

**POST** `/auth/login`

Authenticate a user.

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "SecurePass123!"
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "user": {
      "id": "uuid",
      "email": "user@example.com",
      "username": "johndoe",
      "full_name": "John Doe"
    },
    "access_token": "eyJhbGc...",
    "expires_in": 900
  }
}
```

**Errors:**
- `400` - Invalid credentials
- `401` - Account not verified or disabled
- `429` - Too many failed attempts (rate limited)

---

### Refresh Token

**POST** `/auth/refresh`

Get a new access token using refresh token.

**Headers:**
```
Cookie: refresh_token=<refresh_token>
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "access_token": "eyJhbGc...",
    "expires_in": 900
  }
}
```

**Errors:**
- `401` - Invalid or expired refresh token

---

### Logout

**POST** `/auth/logout`

Invalidate current session.

**Headers:**
```
Authorization: Bearer <access_token>
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "message": "Logged out successfully"
  }
}
```

---

## Users

### Get Current User

**GET** `/users/me`

Get authenticated user profile.

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "id": "uuid",
    "email": "user@example.com",
    "username": "johndoe",
    "full_name": "John Doe",
    "avatar_url": "https://...",
    "email_verified": true,
    "created_at": "2026-04-06T12:00:00Z",
    "last_login_at": "2026-04-06T12:00:00Z"
  }
}
```

---

### Update User Profile

**PUT** `/users/me`

Update current user profile.

**Request Body:**
```json
{
  "full_name": "John Smith",
  "avatar_url": "https://..."
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "id": "uuid",
    "email": "user@example.com",
    "username": "johndoe",
    "full_name": "John Smith",
    "avatar_url": "https://...",
    "updated_at": "2026-04-06T12:00:00Z"
  }
}
```

---

### Get User Preferences

**GET** `/users/me/preferences`

Get user preferences.

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "theme": "dark",
    "language": "en",
    "timezone": "America/New_York",
    "date_format": "MM/DD/YYYY",
    "time_format": "12h",
    "notifications_enabled": true,
    "email_notifications": true,
    "default_category_id": "uuid",
    "default_priority": "medium"
  }
}
```

---

### Update User Preferences

**PUT** `/users/me/preferences`

Update user preferences.

**Request Body:**
```json
{
  "theme": "dark",
  "language": "en",
  "notifications_enabled": true
}
```

**Response:** `200 OK`

---

## Todos

### Get All Todos

**GET** `/todos`

Get all todos for authenticated user with optional filtering.

**Query Parameters:**
- `status` - Filter by status (pending, in_progress, completed, archived)
- `priority` - Filter by priority (low, medium, high, urgent)
- `category` - Filter by category ID
- `tags` - Comma-separated tag IDs
- `search` - Search in title/description
- `due_before` - ISO date (e.g., 2026-04-10T00:00:00Z)
- `due_after` - ISO date
- `is_completed` - Boolean (true/false)
- `sort` - Sort field (created_at, due_date, priority, title)
- `order` - Sort order (asc, desc)
- `page` - Page number (default: 1)
- `limit` - Items per page (default: 20, max: 100)

**Example:**
```
GET /todos?status=pending&priority=high&sort=due_date&order=asc&page=1&limit=20
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": [
    {
      "id": "uuid",
      "user_id": "uuid",
      "category_id": "uuid",
      "title": "Complete project documentation",
      "description": "Write comprehensive API docs",
      "status": "in_progress",
      "priority": "high",
      "due_date": "2026-04-10T17:00:00Z",
      "completed_at": null,
      "is_completed": false,
      "position": 0,
      "created_at": "2026-04-06T12:00:00Z",
      "updated_at": "2026-04-06T12:00:00Z",
      "category": {
        "id": "uuid",
        "name": "Work",
        "color": "#3B82F6"
      },
      "tags": [
        {
          "id": "uuid",
          "name": "documentation",
          "color": "#6B7280"
        }
      ],
      "subtasks_count": 5,
      "completed_subtasks_count": 2
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 20,
    "total": 45,
    "total_pages": 3,
    "has_next": true,
    "has_prev": false
  }
}
```

---

### Create Todo

**POST** `/todos`

Create a new todo.

**Request Body:**
```json
{
  "title": "Complete project documentation",
  "description": "Write comprehensive API docs",
  "category_id": "uuid",
  "priority": "high",
  "status": "pending",
  "due_date": "2026-04-10T17:00:00Z",
  "reminder_at": "2026-04-10T16:00:00Z",
  "tags": ["uuid1", "uuid2"],
  "subtasks": [
    {
      "title": "Write authentication docs",
      "position": 0
    },
    {
      "title": "Write API endpoints docs",
      "position": 1
    }
  ]
}
```

**Response:** `201 Created`
```json
{
  "success": true,
  "data": {
    "id": "uuid",
    "user_id": "uuid",
    "title": "Complete project documentation",
    "description": "Write comprehensive API docs",
    "status": "pending",
    "priority": "high",
    "due_date": "2026-04-10T17:00:00Z",
    "is_completed": false,
    "created_at": "2026-04-06T12:00:00Z",
    "category": { ... },
    "tags": [ ... ],
    "subtasks": [ ... ]
  }
}
```

**Errors:**
- `400` - Validation error
- `404` - Category or tag not found

---

### Get Todo by ID

**GET** `/todos/:id`

Get a specific todo by ID.

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "id": "uuid",
    "user_id": "uuid",
    "category_id": "uuid",
    "title": "Complete project documentation",
    "description": "Write comprehensive API docs",
    "status": "in_progress",
    "priority": "high",
    "due_date": "2026-04-10T17:00:00Z",
    "completed_at": null,
    "is_completed": false,
    "created_at": "2026-04-06T12:00:00Z",
    "updated_at": "2026-04-06T12:00:00Z",
    "category": { ... },
    "tags": [ ... ],
    "subtasks": [ ... ],
    "attachments": [ ... ],
    "comments": [ ... ],
    "shared_with": [ ... ]
  }
}
```

**Errors:**
- `404` - Todo not found
- `403` - No access to this todo

---

### Update Todo

**PUT** `/todos/:id`

Update a todo.

**Request Body:**
```json
{
  "title": "Updated title",
  "description": "Updated description",
  "priority": "urgent",
  "due_date": "2026-04-12T17:00:00Z"
}
```

**Response:** `200 OK`

**Errors:**
- `404` - Todo not found
- `403` - No edit permission
- `400` - Validation error

---

### Delete Todo

**DELETE** `/todos/:id`

Delete a todo.

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "message": "Todo deleted successfully"
  }
}
```

**Errors:**
- `404` - Todo not found
- `403` - No delete permission

---

### Toggle Todo Completion

**PATCH** `/todos/:id/toggle`

Toggle todo completion status.

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "id": "uuid",
    "is_completed": true,
    "completed_at": "2026-04-06T12:00:00Z",
    "status": "completed"
  }
}
```

---

### Bulk Update Todos

**POST** `/todos/bulk`

Update multiple todos at once.

**Request Body:**
```json
{
  "todo_ids": ["uuid1", "uuid2", "uuid3"],
  "updates": {
    "status": "completed",
    "is_completed": true
  }
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "updated_count": 3,
    "todos": [ ... ]
  }
}
```

---

### Bulk Delete Todos

**DELETE** `/todos/bulk`

Delete multiple todos at once.

**Request Body:**
```json
{
  "todo_ids": ["uuid1", "uuid2", "uuid3"]
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "deleted_count": 3
  }
}
```

---

## Categories

### Get All Categories

**GET** `/categories`

Get all categories for authenticated user.

**Response:** `200 OK`
```json
{
  "success": true,
  "data": [
    {
      "id": "uuid",
      "user_id": "uuid",
      "name": "Work",
      "color": "#3B82F6",
      "icon": "briefcase",
      "position": 0,
      "created_at": "2026-04-06T12:00:00Z",
      "todos_count": 15
    }
  ]
}
```

---

### Create Category

**POST** `/categories`

Create a new category.

**Request Body:**
```json
{
  "name": "Personal",
  "color": "#10B981",
  "icon": "home"
}
```

**Response:** `201 Created`

**Errors:**
- `400` - Validation error
- `409` - Category name already exists

---

### Update Category

**PUT** `/categories/:id`

Update a category.

**Request Body:**
```json
{
  "name": "Work Projects",
  "color": "#EF4444"
}
```

**Response:** `200 OK`

---

### Delete Category

**DELETE** `/categories/:id`

Delete a category (todos will have category_id set to NULL).

**Response:** `200 OK`

---

## Tags

### Get All Tags

**GET** `/tags`

Get all tags for authenticated user.

**Response:** `200 OK`
```json
{
  "success": true,
  "data": [
    {
      "id": "uuid",
      "user_id": "uuid",
      "name": "urgent",
      "color": "#EF4444",
      "created_at": "2026-04-06T12:00:00Z",
      "usage_count": 8
    }
  ]
}
```

---

### Create Tag

**POST** `/tags`

Create a new tag.

**Request Body:**
```json
{
  "name": "important",
  "color": "#F59E0B"
}
```

**Response:** `201 Created`

---

### Update Tag

**PUT** `/tags/:id`

Update a tag.

**Response:** `200 OK`

---

### Delete Tag

**DELETE** `/tags/:id`

Delete a tag (removes from all todos).

**Response:** `200 OK`

---

## Subtasks

### Get Subtasks

**GET** `/todos/:todoId/subtasks`

Get all subtasks for a todo.

**Response:** `200 OK`
```json
{
  "success": true,
  "data": [
    {
      "id": "uuid",
      "todo_id": "uuid",
      "title": "Research topic",
      "is_completed": true,
      "completed_at": "2026-04-06T12:00:00Z",
      "position": 0,
      "created_at": "2026-04-06T12:00:00Z"
    }
  ]
}
```

---

### Create Subtask

**POST** `/todos/:todoId/subtasks`

Create a new subtask.

**Request Body:**
```json
{
  "title": "Write introduction",
  "position": 0
}
```

**Response:** `201 Created`

---

### Update Subtask

**PUT** `/todos/:todoId/subtasks/:id`

Update a subtask.

**Response:** `200 OK`

---

### Delete Subtask

**DELETE** `/todos/:todoId/subtasks/:id`

Delete a subtask.

**Response:** `200 OK`

---

### Toggle Subtask

**PATCH** `/todos/:todoId/subtasks/:id/toggle`

Toggle subtask completion.

**Response:** `200 OK`

---

## Comments

### Get Comments

**GET** `/todos/:todoId/comments`

Get all comments for a todo.

**Response:** `200 OK`
```json
{
  "success": true,
  "data": [
    {
      "id": "uuid",
      "todo_id": "uuid",
      "user_id": "uuid",
      "content": "This looks good!",
      "created_at": "2026-04-06T12:00:00Z",
      "updated_at": "2026-04-06T12:00:00Z",
      "user": {
        "id": "uuid",
        "username": "johndoe",
        "avatar_url": "https://..."
      }
    }
  ]
}
```

---

### Create Comment

**POST** `/todos/:todoId/comments`

Add a comment to a todo.

**Request Body:**
```json
{
  "content": "Great progress on this!"
}
```

**Response:** `201 Created`

---

### Update Comment

**PUT** `/todos/:todoId/comments/:id`

Update a comment.

**Response:** `200 OK`

---

### Delete Comment

**DELETE** `/todos/:todoId/comments/:id`

Delete a comment.

**Response:** `200 OK`

---

## Sharing

### Get Shared Users

**GET** `/todos/:todoId/shares`

Get list of users a todo is shared with.

**Response:** `200 OK`
```json
{
  "success": true,
  "data": [
    {
      "user_id": "uuid",
      "username": "janedoe",
      "email": "jane@example.com",
      "permission": "edit",
      "shared_at": "2026-04-06T12:00:00Z"
    }
  ]
}
```

---

### Share Todo

**POST** `/todos/:todoId/shares`

Share a todo with another user.

**Request Body:**
```json
{
  "user_id": "uuid",
  "permission": "edit"
}
```

**Response:** `201 Created`

---

### Update Share Permission

**PUT** `/todos/:todoId/shares/:userId`

Update sharing permission.

**Request Body:**
```json
{
  "permission": "view"
}
```

**Response:** `200 OK`

---

### Revoke Share

**DELETE** `/todos/:todoId/shares/:userId`

Stop sharing a todo with a user.

**Response:** `200 OK`

---

## Statistics

### Get Overview Stats

**GET** `/stats/overview`

Get overview statistics.

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "total_todos": 50,
    "completed_todos": 30,
    "pending_todos": 15,
    "in_progress_todos": 5,
    "overdue_todos": 3,
    "completion_rate": 60.0,
    "todos_created_this_week": 8,
    "todos_completed_this_week": 12
  }
}
```

---

### Get Productivity Metrics

**GET** `/stats/productivity`

Get productivity metrics over time.

**Query Parameters:**
- `period` - Time period (week, month, year)

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "period": "week",
    "metrics": [
      {
        "date": "2026-04-01",
        "created": 5,
        "completed": 8
      },
      {
        "date": "2026-04-02",
        "created": 3,
        "completed": 4
      }
    ]
  }
}
```

---

## WebSocket Events

### Connection

**Client → Server:**
```javascript
socket.emit('authenticate', { token: '<access_token>' });
```

**Server → Client:**
```javascript
socket.on('authenticated', (data) => {
  // { userId, username }
});

socket.on('unauthorized', (error) => {
  // { message }
});
```

---

### Todo Events

**Server → Client:**

```javascript
// New todo created
socket.on('todo:created', (todo) => {
  // { id, title, ... }
});

// Todo updated
socket.on('todo:updated', (todo) => {
  // { id, title, ... }
});

// Todo deleted
socket.on('todo:deleted', (data) => {
  // { todoId }
});

// Todo completion toggled
socket.on('todo:toggled', (data) => {
  // { todoId, isCompleted }
});
```

---

### Comment Events

**Client → Server:**
```javascript
socket.emit('comment:create', {
  todoId: 'uuid',
  content: 'Great work!'
});
```

**Server → Client:**
```javascript
socket.on('comment:created', (comment) => {
  // { id, todoId, content, user }
});
```

---

### Typing Indicators

**Client → Server:**
```javascript
socket.emit('typing:start', { todoId: 'uuid' });
socket.emit('typing:stop', { todoId: 'uuid' });
```

**Server → Client:**
```javascript
socket.on('typing', (data) => {
  // { todoId, userId, username, isTyping }
});
```

---

### User Presence

**Server → Client:**
```javascript
socket.on('user:online', (data) => {
  // { userId, username }
});

socket.on('user:offline', (data) => {
  // { userId, username }
});
```

---

## Error Codes

| Code | HTTP Status | Description |
|------|-------------|-------------|
| `VALIDATION_ERROR` | 400 | Input validation failed |
| `UNAUTHORIZED` | 401 | Authentication required |
| `INVALID_CREDENTIALS` | 401 | Wrong email/password |
| `TOKEN_EXPIRED` | 401 | Access token expired |
| `FORBIDDEN` | 403 | Insufficient permissions |
| `NOT_FOUND` | 404 | Resource not found |
| `CONFLICT` | 409 | Resource already exists |
| `RATE_LIMIT_EXCEEDED` | 429 | Too many requests |
| `INTERNAL_ERROR` | 500 | Server error |

---

## Rate Limiting

| Endpoint | Limit |
|----------|-------|
| `/auth/login` | 5 requests / 15 minutes |
| `/auth/register` | 3 requests / hour |
| `/auth/refresh` | 10 requests / minute |
| All other endpoints | 100 requests / minute |

Rate limit headers are included in responses:
```
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 95
X-RateLimit-Reset: 1712415600
```
