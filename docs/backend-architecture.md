# Backend Architecture - Todo List Application

## Overview

The backend is built using Node.js with Express.js and TypeScript, following a layered architecture pattern. It provides RESTful APIs, real-time WebSocket communication, and handles authentication, authorization, and data persistence.

---

## Technology Stack

### Core Technologies
- **Node.js 18+** - JavaScript runtime
- **Express.js** - Web framework
- **TypeScript 5+** - Type safety
- **Socket.IO** - Real-time bidirectional communication

### Database & ORM
- **PostgreSQL** - Primary relational database
- **TypeORM** or **Prisma** - ORM for database operations
- **Redis** - Caching and session storage
- **node-postgres (pg)** - PostgreSQL client

### Authentication & Security
- **Passport.js** - Authentication middleware
- **jsonwebtoken** - JWT token generation/validation
- **bcrypt** - Password hashing
- **Helmet** - Security headers
- **express-rate-limit** - Rate limiting
- **cors** - Cross-origin resource sharing

### Validation & Utilities
- **Zod** - Schema validation
- **class-validator** - Decorator-based validation
- **date-fns** - Date manipulation
- **nanoid** or **uuid** - Unique ID generation

### Logging & Monitoring
- **Winston** - Logging
- **Morgan** - HTTP request logging
- **Prometheus** - Metrics collection
- **Grafana** - Metrics visualization

### Testing
- **Jest** - Unit and integration testing
- **Supertest** - HTTP assertions
- **ts-jest** - TypeScript support for Jest

### Email & Notifications
- **Nodemailer** - Email sending
- **Bull** - Job queue for async tasks

---

## Project Structure

```
server/
├── src/
│   ├── config/
│   │   ├── database.ts              # Database connection config
│   │   ├── redis.ts                 # Redis client config
│   │   ├── passport.ts              # Passport strategies
│   │   ├── socket.ts                # Socket.IO setup
│   │   ├── logger.ts                # Winston logger config
│   │   └── env.ts                   # Environment variables
│   │
│   ├── controllers/
│   │   ├── auth.controller.ts       # Authentication endpoints
│   │   ├── todo.controller.ts       # Todo CRUD endpoints
│   │   ├── user.controller.ts       # User management
│   │   ├── category.controller.ts   # Category management
│   │   ├── tag.controller.ts        # Tag management
│   │   └── stats.controller.ts      # Statistics endpoints
│   │
│   ├── models/                      # Database entities
│   │   ├── User.model.ts
│   │   ├── Todo.model.ts
│   │   ├── Category.model.ts
│   │   ├── Tag.model.ts
│   │   ├── Subtask.model.ts
│   │   ├── Comment.model.ts
│   │   ├── Attachment.model.ts
│   │   └── RefreshToken.model.ts
│   │
│   ├── repositories/                # Data access layer
│   │   ├── base.repository.ts       # Base repository class
│   │   ├── user.repository.ts
│   │   ├── todo.repository.ts
│   │   ├── category.repository.ts
│   │   └── tag.repository.ts
│   │
│   ├── services/                    # Business logic layer
│   │   ├── auth.service.ts          # Authentication logic
│   │   ├── todo.service.ts          # Todo business logic
│   │   ├── user.service.ts          # User management logic
│   │   ├── email.service.ts         # Email sending
│   │   ├── cache.service.ts         # Redis caching
│   │   ├── notification.service.ts  # Push notifications
│   │   └── storage.service.ts       # File storage (S3)
│   │
│   ├── middlewares/
│   │   ├── auth.middleware.ts       # JWT authentication
│   │   ├── validation.middleware.ts # Request validation
│   │   ├── error.middleware.ts      # Error handling
│   │   ├── rateLimit.middleware.ts  # Rate limiting
│   │   ├── logger.middleware.ts     # Request logging
│   │   ├── cors.middleware.ts       # CORS config
│   │   └── upload.middleware.ts     # File upload
│   │
│   ├── routes/
│   │   ├── index.ts                 # Route aggregation
│   │   ├── auth.routes.ts           # Auth routes
│   │   ├── todo.routes.ts           # Todo routes
│   │   ├── user.routes.ts           # User routes
│   │   ├── category.routes.ts       # Category routes
│   │   ├── tag.routes.ts            # Tag routes
│   │   └── stats.routes.ts          # Stats routes
│   │
│   ├── socket/
│   │   ├── index.ts                 # Socket.IO setup
│   │   ├── handlers/
│   │   │   ├── todo.handler.ts      # Todo real-time events
│   │   │   ├── comment.handler.ts   # Comment events
│   │   │   └── typing.handler.ts    # Typing indicators
│   │   └── middlewares/
│   │       └── auth.middleware.ts   # Socket auth
│   │
│   ├── validators/                  # Zod validation schemas
│   │   ├── auth.validator.ts
│   │   ├── todo.validator.ts
│   │   ├── user.validator.ts
│   │   ├── category.validator.ts
│   │   └── common.validator.ts
│   │
│   ├── types/
│   │   ├── express.d.ts             # Express type extensions
│   │   ├── socket.d.ts              # Socket.IO types
│   │   ├── todo.types.ts
│   │   ├── user.types.ts
│   │   └── common.types.ts
│   │
│   ├── utils/
│   │   ├── jwt.ts                   # JWT utilities
│   │   ├── bcrypt.ts                # Password hashing
│   │   ├── errors.ts                # Custom error classes
│   │   ├── response.ts              # Response formatters
│   │   ├── pagination.ts            # Pagination helpers
│   │   └── validators.ts            # Common validators
│   │
│   ├── jobs/                        # Background jobs
│   │   ├── email.job.ts             # Email queue
│   │   ├── reminder.job.ts          # Todo reminders
│   │   └── cleanup.job.ts           # Database cleanup
│   │
│   ├── database/
│   │   ├── migrations/              # Database migrations
│   │   ├── seeds/                   # Seed data
│   │   └── index.ts                 # Database initialization
│   │
│   ├── app.ts                       # Express app setup
│   └── server.ts                    # Server entry point
│
├── tests/
│   ├── unit/                        # Unit tests
│   │   ├── services/
│   │   ├── repositories/
│   │   └── utils/
│   ├── integration/                 # Integration tests
│   │   ├── auth.test.ts
│   │   ├── todos.test.ts
│   │   └── users.test.ts
│   ├── e2e/                         # End-to-end tests
│   └── fixtures/                    # Test data
│
├── .env.example
├── .eslintrc.js
├── .prettierrc
├── tsconfig.json
├── jest.config.js
├── package.json
└── README.md
```

---

## Layered Architecture

### Layer Responsibilities

```
┌─────────────────────────────────────────────────────┐
│               HTTP Layer (Routes)                    │
│  - Endpoint definitions                             │
│  - Route parameters                                 │
└────────────────────┬────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────┐
│            Controller Layer                          │
│  - Request/Response handling                        │
│  - Input extraction                                 │
│  - Response formatting                              │
└────────────────────┬────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────┐
│             Service Layer                            │
│  - Business logic                                   │
│  - Transaction management                           │
│  - Cross-cutting concerns                           │
└────────────────────┬────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────┐
│           Repository Layer                           │
│  - Data access abstraction                          │
│  - Query building                                   │
│  - Database operations                              │
└────────────────────┬────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────┐
│             Database Layer                           │
│  - PostgreSQL                                       │
│  - Redis                                            │
└─────────────────────────────────────────────────────┘
```

---

## Core Components

### 1. Express App Setup

```typescript
// src/app.ts
import express, { Application } from 'express';
import helmet from 'helmet';
import cors from 'cors';
import morgan from 'morgan';
import { errorMiddleware } from './middlewares/error.middleware';
import { corsOptions } from './middlewares/cors.middleware';
import routes from './routes';

export const createApp = (): Application => {
  const app = express();
  
  // Security middleware
  app.use(helmet());
  app.use(cors(corsOptions));
  
  // Body parsing
  app.use(express.json({ limit: '10mb' }));
  app.use(express.urlencoded({ extended: true, limit: '10mb' }));
  
  // Logging
  app.use(morgan('combined'));
  
  // Health check
  app.get('/health', (req, res) => {
    res.json({ status: 'ok', timestamp: new Date().toISOString() });
  });
  
  // API routes
  app.use('/api/v1', routes);
  
  // Error handling (must be last)
  app.use(errorMiddleware);
  
  return app;
};
```

### 2. Server Entry Point

```typescript
// src/server.ts
import http from 'http';
import { createApp } from './app';
import { initDatabase } from './database';
import { initRedis } from './config/redis';
import { initSocketIO } from './socket';
import { logger } from './config/logger';
import { env } from './config/env';

const startServer = async () => {
  try {
    // Initialize database
    await initDatabase();
    logger.info('Database connected');
    
    // Initialize Redis
    await initRedis();
    logger.info('Redis connected');
    
    // Create Express app
    const app = createApp();
    
    // Create HTTP server
    const server = http.createServer(app);
    
    // Initialize Socket.IO
    initSocketIO(server);
    logger.info('Socket.IO initialized');
    
    // Start server
    const PORT = env.PORT || 3000;
    server.listen(PORT, () => {
      logger.info(`Server running on port ${PORT}`);
    });
    
    // Graceful shutdown
    const shutdown = async () => {
      logger.info('Shutting down gracefully...');
      server.close(() => {
        logger.info('Server closed');
        process.exit(0);
      });
    };
    
    process.on('SIGTERM', shutdown);
    process.on('SIGINT', shutdown);
    
  } catch (error) {
    logger.error('Failed to start server:', error);
    process.exit(1);
  }
};

startServer();
```

---

## Controller Layer

### Example: Todo Controller

```typescript
// src/controllers/todo.controller.ts
import { Request, Response, NextFunction } from 'express';
import { TodoService } from '../services/todo.service';
import { AuthRequest } from '../types/express';
import { CreateTodoDTO, UpdateTodoDTO, TodoFilters } from '../types/todo.types';
import { successResponse, paginatedResponse } from '../utils/response';
import { AppError } from '../utils/errors';

export class TodoController {
  constructor(private todoService: TodoService) {}
  
  getTodos = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const userId = req.user!.id;
      const filters: TodoFilters = {
        status: req.query.status as string,
        priority: req.query.priority as string,
        categoryId: req.query.category as string,
        search: req.query.search as string,
        page: parseInt(req.query.page as string) || 1,
        limit: parseInt(req.query.limit as string) || 20
      };
      
      const result = await this.todoService.getTodos(userId, filters);
      
      return res.json(paginatedResponse(result.data, result.pagination));
    } catch (error) {
      next(error);
    }
  };
  
  getTodoById = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const userId = req.user!.id;
      const todoId = req.params.id;
      
      const todo = await this.todoService.getTodoById(userId, todoId);
      
      if (!todo) {
        throw new AppError('Todo not found', 404, 'NOT_FOUND');
      }
      
      return res.json(successResponse(todo));
    } catch (error) {
      next(error);
    }
  };
  
  createTodo = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const userId = req.user!.id;
      const todoData: CreateTodoDTO = req.body;
      
      const todo = await this.todoService.createTodo(userId, todoData);
      
      return res.status(201).json(successResponse(todo));
    } catch (error) {
      next(error);
    }
  };
  
  updateTodo = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const userId = req.user!.id;
      const todoId = req.params.id;
      const updateData: UpdateTodoDTO = req.body;
      
      const todo = await this.todoService.updateTodo(userId, todoId, updateData);
      
      return res.json(successResponse(todo));
    } catch (error) {
      next(error);
    }
  };
  
  deleteTodo = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const userId = req.user!.id;
      const todoId = req.params.id;
      
      await this.todoService.deleteTodo(userId, todoId);
      
      return res.json(successResponse({ message: 'Todo deleted successfully' }));
    } catch (error) {
      next(error);
    }
  };
  
  toggleTodo = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const userId = req.user!.id;
      const todoId = req.params.id;
      
      const todo = await this.todoService.toggleComplete(userId, todoId);
      
      return res.json(successResponse(todo));
    } catch (error) {
      next(error);
    }
  };
}
```

---

## Service Layer

### Example: Todo Service

```typescript
// src/services/todo.service.ts
import { TodoRepository } from '../repositories/todo.repository';
import { CacheService } from './cache.service';
import { socketService } from '../socket';
import { CreateTodoDTO, UpdateTodoDTO, TodoFilters, Todo } from '../types/todo.types';
import { AppError } from '../utils/errors';
import { logger } from '../config/logger';

export class TodoService {
  constructor(
    private todoRepository: TodoRepository,
    private cacheService: CacheService
  ) {}
  
  async getTodos(userId: string, filters: TodoFilters) {
    const cacheKey = `todos:${userId}:${JSON.stringify(filters)}`;
    
    // Try cache first
    const cached = await this.cacheService.get(cacheKey);
    if (cached) {
      return JSON.parse(cached);
    }
    
    // Fetch from database
    const result = await this.todoRepository.findByUserId(userId, filters);
    
    // Cache for 5 minutes
    await this.cacheService.set(cacheKey, JSON.stringify(result), 300);
    
    return result;
  }
  
  async getTodoById(userId: string, todoId: string): Promise<Todo | null> {
    const todo = await this.todoRepository.findById(todoId);
    
    if (!todo) {
      return null;
    }
    
    // Check access permissions
    const hasAccess = await this.checkAccess(userId, todoId);
    if (!hasAccess) {
      throw new AppError('Access denied', 403, 'FORBIDDEN');
    }
    
    return todo;
  }
  
  async createTodo(userId: string, data: CreateTodoDTO): Promise<Todo> {
    // Validate category belongs to user
    if (data.categoryId) {
      const categoryExists = await this.validateUserCategory(userId, data.categoryId);
      if (!categoryExists) {
        throw new AppError('Category not found', 404, 'NOT_FOUND');
      }
    }
    
    // Create todo
    const todo = await this.todoRepository.create({
      ...data,
      userId
    });
    
    // Invalidate cache
    await this.invalidateUserTodosCache(userId);
    
    // Emit real-time event
    socketService.emitToUser(userId, 'todo:created', todo);
    
    // Log activity
    logger.info(`Todo created: ${todo.id} by user ${userId}`);
    
    return todo;
  }
  
  async updateTodo(userId: string, todoId: string, data: UpdateTodoDTO): Promise<Todo> {
    // Check ownership or edit permission
    const hasEditPermission = await this.checkEditPermission(userId, todoId);
    if (!hasEditPermission) {
      throw new AppError('No edit permission', 403, 'FORBIDDEN');
    }
    
    // Update todo
    const todo = await this.todoRepository.update(todoId, data);
    
    if (!todo) {
      throw new AppError('Todo not found', 404, 'NOT_FOUND');
    }
    
    // Invalidate cache
    await this.invalidateUserTodosCache(userId);
    
    // Emit real-time event to owner and shared users
    const sharedUsers = await this.getSharedUsers(todoId);
    socketService.emitToUsers([userId, ...sharedUsers], 'todo:updated', todo);
    
    logger.info(`Todo updated: ${todo.id} by user ${userId}`);
    
    return todo;
  }
  
  async deleteTodo(userId: string, todoId: string): Promise<void> {
    // Check ownership
    const todo = await this.todoRepository.findById(todoId);
    if (!todo || todo.userId !== userId) {
      throw new AppError('Todo not found or access denied', 404, 'NOT_FOUND');
    }
    
    // Delete todo
    await this.todoRepository.delete(todoId);
    
    // Invalidate cache
    await this.invalidateUserTodosCache(userId);
    
    // Emit real-time event
    socketService.emitToUser(userId, 'todo:deleted', { todoId });
    
    logger.info(`Todo deleted: ${todoId} by user ${userId}`);
  }
  
  async toggleComplete(userId: string, todoId: string): Promise<Todo> {
    const todo = await this.getTodoById(userId, todoId);
    
    if (!todo) {
      throw new AppError('Todo not found', 404, 'NOT_FOUND');
    }
    
    const updated = await this.todoRepository.update(todoId, {
      isCompleted: !todo.isCompleted,
      completedAt: !todo.isCompleted ? new Date() : null,
      status: !todo.isCompleted ? 'completed' : 'pending'
    });
    
    // Invalidate cache
    await this.invalidateUserTodosCache(userId);
    
    // Emit real-time event
    socketService.emitToUser(userId, 'todo:toggled', updated);
    
    return updated!;
  }
  
  private async checkAccess(userId: string, todoId: string): Promise<boolean> {
    const todo = await this.todoRepository.findById(todoId);
    
    if (!todo) {
      return false;
    }
    
    // Owner has access
    if (todo.userId === userId) {
      return true;
    }
    
    // Check if shared with user
    const isShared = await this.todoRepository.isSharedWith(todoId, userId);
    return isShared;
  }
  
  private async checkEditPermission(userId: string, todoId: string): Promise<boolean> {
    const todo = await this.todoRepository.findById(todoId);
    
    if (!todo) {
      return false;
    }
    
    // Owner can edit
    if (todo.userId === userId) {
      return true;
    }
    
    // Check if user has edit permission
    const permission = await this.todoRepository.getSharePermission(todoId, userId);
    return permission === 'edit' || permission === 'admin';
  }
  
  private async validateUserCategory(userId: string, categoryId: string): Promise<boolean> {
    // Implementation to check category ownership
    return true; // Placeholder
  }
  
  private async getSharedUsers(todoId: string): Promise<string[]> {
    return this.todoRepository.getSharedUserIds(todoId);
  }
  
  private async invalidateUserTodosCache(userId: string): Promise<void> {
    const pattern = `todos:${userId}:*`;
    await this.cacheService.deleteByPattern(pattern);
  }
}
```

---

## Repository Layer

### Example: Todo Repository

```typescript
// src/repositories/todo.repository.ts
import { Repository } from 'typeorm';
import { AppDataSource } from '../database';
import { Todo } from '../models/Todo.model';
import { TodoFilters } from '../types/todo.types';

export class TodoRepository {
  private repository: Repository<Todo>;
  
  constructor() {
    this.repository = AppDataSource.getRepository(Todo);
  }
  
  async findById(id: string): Promise<Todo | null> {
    return this.repository.findOne({
      where: { id },
      relations: ['category', 'tags', 'subtasks', 'comments']
    });
  }
  
  async findByUserId(userId: string, filters: TodoFilters) {
    const query = this.repository
      .createQueryBuilder('todo')
      .leftJoinAndSelect('todo.category', 'category')
      .leftJoinAndSelect('todo.tags', 'tags')
      .where('todo.userId = :userId', { userId });
    
    // Apply filters
    if (filters.status) {
      query.andWhere('todo.status = :status', { status: filters.status });
    }
    
    if (filters.priority) {
      query.andWhere('todo.priority = :priority', { priority: filters.priority });
    }
    
    if (filters.categoryId) {
      query.andWhere('todo.categoryId = :categoryId', { categoryId: filters.categoryId });
    }
    
    if (filters.search) {
      query.andWhere(
        '(todo.title ILIKE :search OR todo.description ILIKE :search)',
        { search: `%${filters.search}%` }
      );
    }
    
    if (filters.dueBefore) {
      query.andWhere('todo.dueDate < :dueBefore', { dueBefore: filters.dueBefore });
    }
    
    if (filters.dueAfter) {
      query.andWhere('todo.dueDate > :dueAfter', { dueAfter: filters.dueAfter });
    }
    
    // Apply sorting
    const sortField = filters.sort || 'createdAt';
    const sortOrder = filters.order || 'DESC';
    query.orderBy(`todo.${sortField}`, sortOrder);
    
    // Apply pagination
    const page = filters.page || 1;
    const limit = Math.min(filters.limit || 20, 100); // Max 100
    const skip = (page - 1) * limit;
    
    query.skip(skip).take(limit);
    
    // Execute query
    const [data, total] = await query.getManyAndCount();
    
    return {
      data,
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
        hasNext: page * limit < total,
        hasPrev: page > 1
      }
    };
  }
  
  async create(data: Partial<Todo>): Promise<Todo> {
    const todo = this.repository.create(data);
    return this.repository.save(todo);
  }
  
  async update(id: string, data: Partial<Todo>): Promise<Todo | null> {
    await this.repository.update(id, data);
    return this.findById(id);
  }
  
  async delete(id: string): Promise<void> {
    await this.repository.delete(id);
  }
  
  async isSharedWith(todoId: string, userId: string): Promise<boolean> {
    const result = await this.repository
      .createQueryBuilder('todo')
      .leftJoin('todo.sharedWith', 'shared')
      .where('todo.id = :todoId', { todoId })
      .andWhere('shared.userId = :userId', { userId })
      .getCount();
    
    return result > 0;
  }
  
  async getSharePermission(todoId: string, userId: string): Promise<string | null> {
    const result = await this.repository
      .createQueryBuilder('todo')
      .leftJoin('todo.sharedWith', 'shared')
      .select('shared.permission')
      .where('todo.id = :todoId', { todoId })
      .andWhere('shared.userId = :userId', { userId })
      .getRawOne();
    
    return result?.permission || null;
  }
  
  async getSharedUserIds(todoId: string): Promise<string[]> {
    const results = await this.repository
      .createQueryBuilder('todo')
      .leftJoin('todo.sharedWith', 'shared')
      .select('shared.userId')
      .where('todo.id = :todoId', { todoId })
      .getRawMany();
    
    return results.map(r => r.userId);
  }
}
```

---

## Middleware

### Authentication Middleware

```typescript
// src/middlewares/auth.middleware.ts
import { Request, Response, NextFunction } from 'express';
import { verifyToken } from '../utils/jwt';
import { AppError } from '../utils/errors';
import { AuthRequest } from '../types/express';

export const authenticate = async (
  req: AuthRequest,
  res: Response,
  next: NextFunction
) => {
  try {
    const authHeader = req.headers.authorization;
    
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      throw new AppError('No token provided', 401, 'UNAUTHORIZED');
    }
    
    const token = authHeader.substring(7);
    
    try {
      const decoded = verifyToken(token);
      req.user = decoded;
      next();
    } catch (error) {
      throw new AppError('Invalid or expired token', 401, 'TOKEN_EXPIRED');
    }
  } catch (error) {
    next(error);
  }
};
```

### Validation Middleware

```typescript
// src/middlewares/validation.middleware.ts
import { Request, Response, NextFunction } from 'express';
import { AnyZodObject, ZodError } from 'zod';
import { AppError } from '../utils/errors';

export const validate = (schema: AnyZodObject) => {
  return async (req: Request, res: Response, next: NextFunction) => {
    try {
      await schema.parseAsync({
        body: req.body,
        query: req.query,
        params: req.params
      });
      next();
    } catch (error) {
      if (error instanceof ZodError) {
        const errors = error.errors.map(err => ({
          field: err.path.join('.'),
          message: err.message
        }));
        
        next(new AppError('Validation error', 400, 'VALIDATION_ERROR', errors));
      } else {
        next(error);
      }
    }
  };
};
```

### Error Middleware

```typescript
// src/middlewares/error.middleware.ts
import { Request, Response, NextFunction } from 'express';
import { AppError } from '../utils/errors';
import { logger } from '../config/logger';

export const errorMiddleware = (
  error: Error,
  req: Request,
  res: Response,
  next: NextFunction
) => {
  logger.error('Error:', {
    message: error.message,
    stack: error.stack,
    url: req.url,
    method: req.method
  });
  
  if (error instanceof AppError) {
    return res.status(error.statusCode).json({
      success: false,
      error: {
        code: error.code,
        message: error.message,
        details: error.details
      },
      meta: {
        timestamp: new Date().toISOString()
      }
    });
  }
  
  // Unknown error
  return res.status(500).json({
    success: false,
    error: {
      code: 'INTERNAL_ERROR',
      message: 'An unexpected error occurred'
    },
    meta: {
      timestamp: new Date().toISOString()
    }
  });
};
```

---

## Socket.IO Integration

### Socket Setup

```typescript
// src/socket/index.ts
import { Server as HTTPServer } from 'http';
import { Server, Socket } from 'socket.io';
import { verifyToken } from '../utils/jwt';
import { logger } from '../config/logger';
import { redisClient } from '../config/redis';
import { createAdapter } from '@socket.io/redis-adapter';

let io: Server;

export const initSocketIO = (server: HTTPServer) => {
  io = new Server(server, {
    cors: {
      origin: process.env.CLIENT_URL,
      credentials: true
    }
  });
  
  // Redis adapter for multi-instance support
  const pubClient = redisClient.duplicate();
  const subClient = redisClient.duplicate();
  io.adapter(createAdapter(pubClient, subClient));
  
  // Authentication middleware
  io.use(async (socket, next) => {
    try {
      const token = socket.handshake.auth.token;
      
      if (!token) {
        return next(new Error('Authentication error'));
      }
      
      const decoded = verifyToken(token);
      socket.data.user = decoded;
      next();
    } catch (error) {
      next(new Error('Authentication error'));
    }
  });
  
  io.on('connection', (socket: Socket) => {
    const userId = socket.data.user.id;
    logger.info(`User connected: ${userId}`);
    
    // Join user-specific room
    socket.join(`user:${userId}`);
    
    // Handle disconnection
    socket.on('disconnect', () => {
      logger.info(`User disconnected: ${userId}`);
    });
    
    // Import and register event handlers
    require('./handlers/todo.handler').registerTodoHandlers(io, socket);
    require('./handlers/comment.handler').registerCommentHandlers(io, socket);
  });
  
  return io;
};

export const getIO = (): Server => {
  if (!io) {
    throw new Error('Socket.IO not initialized');
  }
  return io;
};

// Helper service for emitting events
export const socketService = {
  emitToUser: (userId: string, event: string, data: any) => {
    getIO().to(`user:${userId}`).emit(event, data);
  },
  
  emitToUsers: (userIds: string[], event: string, data: any) => {
    userIds.forEach(userId => {
      getIO().to(`user:${userId}`).emit(event, data);
    });
  },
  
  emitToRoom: (room: string, event: string, data: any) => {
    getIO().to(room).emit(event, data);
  }
};
```

---

## Database Configuration

### TypeORM Configuration

```typescript
// src/database/index.ts
import { DataSource } from 'typeorm';
import { env } from '../config/env';

export const AppDataSource = new DataSource({
  type: 'postgres',
  host: env.DB_HOST,
  port: env.DB_PORT,
  username: env.DB_USER,
  password: env.DB_PASSWORD,
  database: env.DB_NAME,
  synchronize: env.NODE_ENV === 'development',
  logging: env.NODE_ENV === 'development',
  entities: ['src/models/**/*.model.ts'],
  migrations: ['src/database/migrations/**/*.ts'],
  subscribers: [],
  ssl: env.NODE_ENV === 'production' ? { rejectUnauthorized: false } : false
});

export const initDatabase = async () => {
  try {
    await AppDataSource.initialize();
    console.log('Database connection established');
  } catch (error) {
    console.error('Database connection error:', error);
    throw error;
  }
};
```

---

## Caching Strategy

### Redis Cache Service

```typescript
// src/services/cache.service.ts
import { redisClient } from '../config/redis';
import { logger } from '../config/logger';

export class CacheService {
  async get(key: string): Promise<string | null> {
    try {
      return await redisClient.get(key);
    } catch (error) {
      logger.error('Cache get error:', error);
      return null;
    }
  }
  
  async set(key: string, value: string, ttl?: number): Promise<void> {
    try {
      if (ttl) {
        await redisClient.setex(key, ttl, value);
      } else {
        await redisClient.set(key, value);
      }
    } catch (error) {
      logger.error('Cache set error:', error);
    }
  }
  
  async delete(key: string): Promise<void> {
    try {
      await redisClient.del(key);
    } catch (error) {
      logger.error('Cache delete error:', error);
    }
  }
  
  async deleteByPattern(pattern: string): Promise<void> {
    try {
      const keys = await redisClient.keys(pattern);
      if (keys.length > 0) {
        await redisClient.del(...keys);
      }
    } catch (error) {
      logger.error('Cache delete by pattern error:', error);
    }
  }
}
```

---

This backend architecture provides a robust, scalable, and maintainable foundation for the todo list application with proper separation of concerns, error handling, and real-time capabilities.
