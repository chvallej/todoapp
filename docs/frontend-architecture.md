# Frontend Architecture - Todo List Application

## Overview

The frontend is built using React 18+ with TypeScript, providing a modern, responsive, and type-safe user interface. The application follows a component-based architecture with Redux Toolkit for state management and real-time capabilities through Socket.IO.

---

## Technology Stack

### Core Technologies
- **React 18+** - UI framework with Concurrent Features
- **TypeScript 5+** - Type safety and developer experience
- **Vite** - Fast build tool and dev server
- **React Router v6** - Client-side routing

### State Management
- **Redux Toolkit** - Simplified Redux with best practices
- **RTK Query** - Powerful data fetching and caching
- **Redux Persist** - Persist state to localStorage

### UI Framework
- **Tailwind CSS** - Utility-first CSS framework
- **shadcn/ui** - High-quality React components
- **Radix UI** - Accessible component primitives
- **Framer Motion** - Animation library

### Real-time Communication
- **Socket.IO Client** - WebSocket communication
- **React Query** - Server state synchronization (optional alternative to RTK Query)

### Forms & Validation
- **React Hook Form** - Performant form handling
- **Zod** - TypeScript-first schema validation

### Utilities
- **date-fns** - Date manipulation
- **clsx** - Conditional className utility
- **axios** - HTTP client

### Testing
- **Vitest** - Fast unit testing
- **React Testing Library** - Component testing
- **Playwright** - E2E testing
- **MSW** - API mocking

---

## Project Structure

```
src/
├── app/
│   ├── store.ts                      # Redux store configuration
│   ├── hooks.ts                      # Typed Redux hooks
│   └── rootReducer.ts                # Combine all reducers
│
├── assets/
│   ├── images/
│   ├── icons/
│   └── fonts/
│
├── components/
│   ├── ui/                           # shadcn/ui components
│   │   ├── button.tsx
│   │   ├── input.tsx
│   │   ├── dialog.tsx
│   │   ├── dropdown-menu.tsx
│   │   ├── checkbox.tsx
│   │   ├── select.tsx
│   │   └── ...
│   │
│   ├── common/                       # Shared components
│   │   ├── Avatar/
│   │   │   ├── Avatar.tsx
│   │   │   ├── Avatar.test.tsx
│   │   │   └── index.ts
│   │   ├── Loading/
│   │   │   ├── Spinner.tsx
│   │   │   ├── Skeleton.tsx
│   │   │   └── index.ts
│   │   ├── ErrorBoundary/
│   │   ├── ConfirmDialog/
│   │   ├── Toast/
│   │   └── Badge/
│   │
│   ├── layout/
│   │   ├── AppLayout/
│   │   │   ├── AppLayout.tsx
│   │   │   ├── Header.tsx
│   │   │   ├── Sidebar.tsx
│   │   │   └── Footer.tsx
│   │   ├── AuthLayout/
│   │   └── EmptyState/
│   │
│   └── features/                     # Feature-specific components
│       ├── todos/
│       │   ├── TodoList/
│       │   │   ├── TodoList.tsx
│       │   │   ├── TodoListItem.tsx
│       │   │   ├── TodoListEmpty.tsx
│       │   │   └── index.ts
│       │   ├── TodoForm/
│       │   │   ├── TodoForm.tsx
│       │   │   ├── TodoFormFields.tsx
│       │   │   └── index.ts
│       │   ├── TodoDetail/
│       │   ├── TodoFilters/
│       │   ├── TodoStats/
│       │   ├── SubtaskList/
│       │   └── CommentSection/
│       ├── categories/
│       │   ├── CategoryList/
│       │   ├── CategoryForm/
│       │   └── CategoryBadge/
│       └── auth/
│           ├── LoginForm/
│           ├── RegisterForm/
│           └── ProtectedRoute/
│
├── features/                         # Redux slices and API
│   ├── auth/
│   │   ├── authSlice.ts             # Auth state management
│   │   ├── authAPI.ts               # RTK Query auth endpoints
│   │   ├── authThunks.ts            # Async thunks
│   │   └── types.ts
│   ├── todos/
│   │   ├── todosSlice.ts
│   │   ├── todosAPI.ts
│   │   ├── todosSelectors.ts        # Memoized selectors
│   │   └── types.ts
│   ├── categories/
│   │   ├── categoriesSlice.ts
│   │   └── categoriesAPI.ts
│   ├── tags/
│   │   ├── tagsSlice.ts
│   │   └── tagsAPI.ts
│   └── ui/
│       └── uiSlice.ts               # UI state (modals, notifications)
│
├── pages/
│   ├── HomePage.tsx
│   ├── TodosPage.tsx
│   ├── TodoDetailPage.tsx
│   ├── LoginPage.tsx
│   ├── RegisterPage.tsx
│   ├── SettingsPage.tsx
│   ├── StatsPage.tsx
│   └── NotFoundPage.tsx
│
├── services/
│   ├── api.ts                       # Axios instance configuration
│   ├── socket.ts                    # Socket.IO client setup
│   ├── storage.ts                   # LocalStorage utilities
│   └── notifications.ts             # Push notifications
│
├── hooks/
│   ├── useAuth.ts                   # Auth hook
│   ├── useTodos.ts                  # Todos hook
│   ├── useWebSocket.ts              # WebSocket hook
│   ├── useLocalStorage.ts           # LocalStorage hook
│   ├── useDebounce.ts               # Debounce hook
│   ├── useMediaQuery.ts             # Responsive hook
│   └── useOnClickOutside.ts
│
├── types/
│   ├── todo.types.ts
│   ├── user.types.ts
│   ├── api.types.ts
│   ├── common.types.ts
│   └── index.ts
│
├── utils/
│   ├── validators.ts                # Zod schemas
│   ├── formatters.ts                # Date, number formatting
│   ├── constants.ts                 # App constants
│   ├── helpers.ts                   # Utility functions
│   └── cn.ts                        # clsx + tailwind-merge
│
├── styles/
│   ├── globals.css                  # Global styles
│   ├── variables.css                # CSS variables
│   └── animations.css               # Custom animations
│
├── lib/
│   └── utils.ts                     # Utility functions
│
├── config/
│   ├── env.ts                       # Environment variables
│   └── routes.ts                    # Route constants
│
├── App.tsx                          # Root component
├── main.tsx                         # Entry point
└── vite-env.d.ts                    # Vite type definitions
```

---

## State Management Architecture

### Redux Store Structure

```typescript
{
  auth: {
    user: User | null,
    isAuthenticated: boolean,
    loading: boolean,
    error: string | null
  },
  todos: {
    items: Todo[],
    selectedTodo: Todo | null,
    filters: TodoFilters,
    sort: SortConfig,
    loading: boolean,
    error: string | null
  },
  categories: {
    items: Category[],
    loading: boolean
  },
  tags: {
    items: Tag[],
    loading: boolean
  },
  ui: {
    sidebarOpen: boolean,
    theme: 'light' | 'dark' | 'auto',
    modals: {
      createTodo: boolean,
      editTodo: boolean,
      confirmDelete: boolean
    },
    notifications: Notification[]
  },
  // RTK Query cache
  api: { ... }
}
```

### State Management Strategy

**Local Component State:**
- Form inputs (controlled components)
- UI animations and transitions
- Temporary UI states (hover, focus)
- Component-specific flags

**Redux Global State:**
- User authentication state
- Todo items and filters
- Categories and tags
- UI state (theme, sidebar, modals)

**Server State (RTK Query):**
- API data fetching
- Caching and invalidation
- Optimistic updates
- Background refetching

---

## Component Architecture

### Component Patterns

**1. Presentational vs Container Components**

```typescript
// Presentational Component (dumb/pure)
interface TodoListItemProps {
  todo: Todo;
  onToggle: (id: string) => void;
  onEdit: (id: string) => void;
  onDelete: (id: string) => void;
}

export const TodoListItem: React.FC<TodoListItemProps> = ({
  todo,
  onToggle,
  onEdit,
  onDelete
}) => {
  return (
    <div className="todo-item">
      {/* Render todo item */}
    </div>
  );
};

// Container Component (smart)
export const TodoListItemContainer: React.FC<{ todoId: string }> = ({ todoId }) => {
  const dispatch = useAppDispatch();
  const todo = useAppSelector(state => 
    state.todos.items.find(t => t.id === todoId)
  );
  
  const handleToggle = () => dispatch(toggleTodo(todo.id));
  const handleEdit = () => dispatch(openEditModal(todo.id));
  const handleDelete = () => dispatch(deleteTodo(todo.id));
  
  if (!todo) return null;
  
  return (
    <TodoListItem
      todo={todo}
      onToggle={handleToggle}
      onEdit={handleEdit}
      onDelete={handleDelete}
    />
  );
};
```

**2. Compound Components Pattern**

```typescript
// For complex components with multiple sub-components
export const TodoForm = ({ children }: PropsWithChildren) => {
  return <form>{children}</form>;
};

TodoForm.Title = ({ children }) => <input type="text" placeholder="Title" />;
TodoForm.Description = ({ children }) => <textarea placeholder="Description" />;
TodoForm.DueDate = ({ children }) => <input type="datetime-local" />;

// Usage
<TodoForm>
  <TodoForm.Title />
  <TodoForm.Description />
  <TodoForm.DueDate />
</TodoForm>
```

**3. Render Props Pattern**

```typescript
interface TodoListProps {
  children: (todos: Todo[]) => React.ReactNode;
}

export const TodoList: React.FC<TodoListProps> = ({ children }) => {
  const todos = useAppSelector(selectFilteredTodos);
  return <>{children(todos)}</>;
};

// Usage
<TodoList>
  {(todos) => (
    todos.map(todo => <TodoListItem key={todo.id} todo={todo} />)
  )}
</TodoList>
```

**4. Custom Hooks Pattern**

```typescript
// useTodoForm hook
export const useTodoForm = (initialTodo?: Todo) => {
  const dispatch = useAppDispatch();
  const [isSubmitting, setIsSubmitting] = useState(false);
  
  const form = useForm<TodoFormData>({
    defaultValues: initialTodo || DEFAULT_TODO_VALUES,
    resolver: zodResolver(todoSchema)
  });
  
  const onSubmit = async (data: TodoFormData) => {
    setIsSubmitting(true);
    try {
      if (initialTodo) {
        await dispatch(updateTodo({ id: initialTodo.id, data }));
      } else {
        await dispatch(createTodo(data));
      }
      form.reset();
    } catch (error) {
      // Handle error
    } finally {
      setIsSubmitting(false);
    }
  };
  
  return {
    form,
    isSubmitting,
    onSubmit: form.handleSubmit(onSubmit)
  };
};
```

---

## Routing Architecture

### Route Configuration

```typescript
// config/routes.ts
export const ROUTES = {
  HOME: '/',
  LOGIN: '/login',
  REGISTER: '/register',
  TODOS: '/todos',
  TODO_DETAIL: '/todos/:id',
  CATEGORIES: '/categories',
  TAGS: '/tags',
  SETTINGS: '/settings',
  STATS: '/stats'
} as const;

// App.tsx
import { RouterProvider, createBrowserRouter } from 'react-router-dom';

const router = createBrowserRouter([
  {
    path: ROUTES.HOME,
    element: <AppLayout />,
    errorElement: <ErrorPage />,
    children: [
      {
        index: true,
        element: <HomePage />
      },
      {
        path: ROUTES.TODOS,
        element: <ProtectedRoute><TodosPage /></ProtectedRoute>
      },
      {
        path: ROUTES.TODO_DETAIL,
        element: <ProtectedRoute><TodoDetailPage /></ProtectedRoute>,
        loader: async ({ params }) => {
          // Data loading before render
          return fetchTodo(params.id);
        }
      },
      {
        path: ROUTES.SETTINGS,
        element: <ProtectedRoute><SettingsPage /></ProtectedRoute>
      }
    ]
  },
  {
    path: ROUTES.LOGIN,
    element: <AuthLayout><LoginPage /></AuthLayout>
  },
  {
    path: ROUTES.REGISTER,
    element: <AuthLayout><RegisterPage /></AuthLayout>
  }
]);

export default function App() {
  return <RouterProvider router={router} />;
}
```

### Protected Routes

```typescript
// components/features/auth/ProtectedRoute.tsx
export const ProtectedRoute: React.FC<PropsWithChildren> = ({ children }) => {
  const isAuthenticated = useAppSelector(state => state.auth.isAuthenticated);
  const location = useLocation();
  
  if (!isAuthenticated) {
    return <Navigate to={ROUTES.LOGIN} state={{ from: location }} replace />;
  }
  
  return <>{children}</>;
};
```

---

## Data Fetching Strategy

### RTK Query API Definition

```typescript
// features/todos/todosAPI.ts
import { createApi, fetchBaseQuery } from '@reduxjs/toolkit/query/react';

export const todosAPI = createApi({
  reducerPath: 'todosAPI',
  baseQuery: fetchBaseQuery({
    baseUrl: '/api/v1',
    prepareHeaders: (headers, { getState }) => {
      const token = (getState() as RootState).auth.token;
      if (token) {
        headers.set('Authorization', `Bearer ${token}`);
      }
      return headers;
    }
  }),
  tagTypes: ['Todo', 'Category', 'Tag'],
  endpoints: (builder) => ({
    getTodos: builder.query<Todo[], TodoFilters>({
      query: (filters) => ({
        url: '/todos',
        params: filters
      }),
      providesTags: (result) =>
        result
          ? [
              ...result.map(({ id }) => ({ type: 'Todo' as const, id })),
              { type: 'Todo', id: 'LIST' }
            ]
          : [{ type: 'Todo', id: 'LIST' }]
    }),
    
    getTodoById: builder.query<Todo, string>({
      query: (id) => `/todos/${id}`,
      providesTags: (result, error, id) => [{ type: 'Todo', id }]
    }),
    
    createTodo: builder.mutation<Todo, CreateTodoDTO>({
      query: (todo) => ({
        url: '/todos',
        method: 'POST',
        body: todo
      }),
      invalidatesTags: [{ type: 'Todo', id: 'LIST' }],
      // Optimistic update
      async onQueryStarted(todo, { dispatch, queryFulfilled }) {
        const patchResult = dispatch(
          todosAPI.util.updateQueryData('getTodos', {}, (draft) => {
            draft.push({ ...todo, id: 'temp', createdAt: new Date().toISOString() });
          })
        );
        try {
          await queryFulfilled;
        } catch {
          patchResult.undo();
        }
      }
    }),
    
    updateTodo: builder.mutation<Todo, { id: string; data: UpdateTodoDTO }>({
      query: ({ id, data }) => ({
        url: `/todos/${id}`,
        method: 'PUT',
        body: data
      }),
      invalidatesTags: (result, error, { id }) => [{ type: 'Todo', id }],
      // Optimistic update
      async onQueryStarted({ id, data }, { dispatch, queryFulfilled }) {
        const patchResult = dispatch(
          todosAPI.util.updateQueryData('getTodoById', id, (draft) => {
            Object.assign(draft, data);
          })
        );
        try {
          await queryFulfilled;
        } catch {
          patchResult.undo();
        }
      }
    }),
    
    deleteTodo: builder.mutation<void, string>({
      query: (id) => ({
        url: `/todos/${id}`,
        method: 'DELETE'
      }),
      invalidatesTags: (result, error, id) => [
        { type: 'Todo', id },
        { type: 'Todo', id: 'LIST' }
      ]
    }),
    
    toggleTodo: builder.mutation<Todo, string>({
      query: (id) => ({
        url: `/todos/${id}/toggle`,
        method: 'PATCH'
      }),
      invalidatesTags: (result, error, id) => [{ type: 'Todo', id }]
    })
  })
});

export const {
  useGetTodosQuery,
  useGetTodoByIdQuery,
  useCreateTodoMutation,
  useUpdateTodoMutation,
  useDeleteTodoMutation,
  useToggleTodoMutation
} = todosAPI;
```

---

## Real-time Communication

### Socket.IO Client Setup

```typescript
// services/socket.ts
import { io, Socket } from 'socket.io-client';
import { store } from '@/app/store';

class SocketService {
  private socket: Socket | null = null;
  
  connect(token: string) {
    this.socket = io(import.meta.env.VITE_API_URL, {
      auth: { token },
      transports: ['websocket', 'polling']
    });
    
    this.setupListeners();
  }
  
  disconnect() {
    if (this.socket) {
      this.socket.disconnect();
      this.socket = null;
    }
  }
  
  private setupListeners() {
    if (!this.socket) return;
    
    this.socket.on('connect', () => {
      console.log('Connected to WebSocket');
    });
    
    this.socket.on('disconnect', () => {
      console.log('Disconnected from WebSocket');
    });
    
    this.socket.on('todo:created', (todo: Todo) => {
      store.dispatch(todosAPI.util.invalidateTags([{ type: 'Todo', id: 'LIST' }]));
    });
    
    this.socket.on('todo:updated', (todo: Todo) => {
      store.dispatch(todosAPI.util.invalidateTags([{ type: 'Todo', id: todo.id }]));
    });
    
    this.socket.on('todo:deleted', ({ todoId }: { todoId: string }) => {
      store.dispatch(todosAPI.util.invalidateTags([
        { type: 'Todo', id: todoId },
        { type: 'Todo', id: 'LIST' }
      ]));
    });
  }
  
  emit(event: string, data: any) {
    if (this.socket) {
      this.socket.emit(event, data);
    }
  }
  
  on(event: string, callback: (data: any) => void) {
    if (this.socket) {
      this.socket.on(event, callback);
    }
  }
  
  off(event: string, callback?: (data: any) => void) {
    if (this.socket) {
      this.socket.off(event, callback);
    }
  }
}

export const socketService = new SocketService();
```

### WebSocket Hook

```typescript
// hooks/useWebSocket.ts
import { useEffect } from 'react';
import { socketService } from '@/services/socket';
import { useAppSelector } from '@/app/hooks';

export const useWebSocket = () => {
  const token = useAppSelector(state => state.auth.token);
  const isAuthenticated = useAppSelector(state => state.auth.isAuthenticated);
  
  useEffect(() => {
    if (isAuthenticated && token) {
      socketService.connect(token);
      
      return () => {
        socketService.disconnect();
      };
    }
  }, [isAuthenticated, token]);
  
  return {
    emit: socketService.emit.bind(socketService),
    on: socketService.on.bind(socketService),
    off: socketService.off.bind(socketService)
  };
};
```

---

## Performance Optimization

### Code Splitting

```typescript
// Lazy load pages
import { lazy, Suspense } from 'react';

const TodosPage = lazy(() => import('@/pages/TodosPage'));
const SettingsPage = lazy(() => import('@/pages/SettingsPage'));

// Usage with loading fallback
<Suspense fallback={<LoadingSpinner />}>
  <TodosPage />
</Suspense>
```

### Memoization

```typescript
// Memoize expensive selectors
import { createSelector } from '@reduxjs/toolkit';

export const selectFilteredTodos = createSelector(
  [(state: RootState) => state.todos.items,
   (state: RootState) => state.todos.filters],
  (todos, filters) => {
    return todos.filter(todo => {
      if (filters.status && todo.status !== filters.status) return false;
      if (filters.priority && todo.priority !== filters.priority) return false;
      if (filters.search && !todo.title.includes(filters.search)) return false;
      return true;
    });
  }
);

// Memoize components
import { memo } from 'react';

export const TodoListItem = memo(({ todo, onToggle }: TodoListItemProps) => {
  // Component implementation
}, (prevProps, nextProps) => {
  return prevProps.todo.id === nextProps.todo.id &&
         prevProps.todo.updatedAt === nextProps.todo.updatedAt;
});
```

### Virtual Scrolling

```typescript
// For large lists
import { useVirtualizer } from '@tanstack/react-virtual';

export const VirtualTodoList = ({ todos }: { todos: Todo[] }) => {
  const parentRef = useRef<HTMLDivElement>(null);
  
  const virtualizer = useVirtualizer({
    count: todos.length,
    getScrollElement: () => parentRef.current,
    estimateSize: () => 80,
    overscan: 5
  });
  
  return (
    <div ref={parentRef} className="h-screen overflow-auto">
      <div
        style={{
          height: `${virtualizer.getTotalSize()}px`,
          position: 'relative'
        }}
      >
        {virtualizer.getVirtualItems().map(virtualItem => (
          <div
            key={virtualItem.key}
            style={{
              position: 'absolute',
              top: 0,
              left: 0,
              width: '100%',
              height: `${virtualItem.size}px`,
              transform: `translateY(${virtualItem.start}px)`
            }}
          >
            <TodoListItem todo={todos[virtualItem.index]} />
          </div>
        ))}
      </div>
    </div>
  );
};
```

---

## Form Handling

### React Hook Form with Zod

```typescript
// utils/validators.ts
import { z } from 'zod';

export const todoSchema = z.object({
  title: z.string().min(1, 'Title is required').max(500),
  description: z.string().optional(),
  categoryId: z.string().uuid().optional(),
  priority: z.enum(['low', 'medium', 'high', 'urgent']),
  status: z.enum(['pending', 'in_progress', 'completed', 'archived']),
  dueDate: z.string().datetime().optional(),
  tags: z.array(z.string().uuid()).optional(),
  subtasks: z.array(z.object({
    title: z.string().min(1),
    position: z.number()
  })).optional()
});

export type TodoFormData = z.infer<typeof todoSchema>;

// components/features/todos/TodoForm.tsx
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';

export const TodoForm = ({ initialTodo }: { initialTodo?: Todo }) => {
  const [createTodo, { isLoading }] = useCreateTodoMutation();
  
  const {
    register,
    handleSubmit,
    formState: { errors }
  } = useForm<TodoFormData>({
    resolver: zodResolver(todoSchema),
    defaultValues: initialTodo || {
      title: '',
      description: '',
      priority: 'medium',
      status: 'pending'
    }
  });
  
  const onSubmit = async (data: TodoFormData) => {
    try {
      await createTodo(data).unwrap();
      // Handle success
    } catch (error) {
      // Handle error
    }
  };
  
  return (
    <form onSubmit={handleSubmit(onSubmit)}>
      <Input
        {...register('title')}
        error={errors.title?.message}
        placeholder="What needs to be done?"
      />
      
      <Textarea
        {...register('description')}
        error={errors.description?.message}
        placeholder="Add description..."
      />
      
      <Select {...register('priority')}>
        <option value="low">Low</option>
        <option value="medium">Medium</option>
        <option value="high">High</option>
        <option value="urgent">Urgent</option>
      </Select>
      
      <Button type="submit" disabled={isLoading}>
        {isLoading ? 'Creating...' : 'Create Todo'}
      </Button>
    </form>
  );
};
```

---

## Error Handling

### Error Boundary

```typescript
// components/common/ErrorBoundary/ErrorBoundary.tsx
import { Component, ErrorInfo, ReactNode } from 'react';

interface Props {
  children: ReactNode;
  fallback?: ReactNode;
}

interface State {
  hasError: boolean;
  error?: Error;
}

export class ErrorBoundary extends Component<Props, State> {
  constructor(props: Props) {
    super(props);
    this.state = { hasError: false };
  }
  
  static getDerivedStateFromError(error: Error): State {
    return { hasError: true, error };
  }
  
  componentDidCatch(error: Error, errorInfo: ErrorInfo) {
    console.error('Error caught by boundary:', error, errorInfo);
    // Send to error tracking service (e.g., Sentry)
  }
  
  render() {
    if (this.state.hasError) {
      return this.props.fallback || (
        <div className="error-fallback">
          <h2>Something went wrong</h2>
          <p>{this.state.error?.message}</p>
          <button onClick={() => this.setState({ hasError: false })}>
            Try again
          </button>
        </div>
      );
    }
    
    return this.props.children;
  }
}
```

### API Error Handling

```typescript
// Centralized error handler
export const handleAPIError = (error: unknown) => {
  if (error instanceof AxiosError) {
    const message = error.response?.data?.error?.message || error.message;
    const code = error.response?.data?.error?.code;
    
    // Show toast notification
    toast.error(message);
    
    // Handle specific error codes
    if (code === 'TOKEN_EXPIRED') {
      // Trigger token refresh
      store.dispatch(refreshToken());
    }
    
    return { message, code };
  }
  
  return { message: 'An unexpected error occurred', code: 'UNKNOWN' };
};
```

---

## Testing Strategy

### Component Testing

```typescript
// components/features/todos/TodoListItem.test.tsx
import { render, screen, fireEvent } from '@testing-library/react';
import { TodoListItem } from './TodoListItem';

describe('TodoListItem', () => {
  const mockTodo: Todo = {
    id: '1',
    title: 'Test todo',
    description: 'Test description',
    status: 'pending',
    priority: 'medium',
    isCompleted: false
  };
  
  it('renders todo item correctly', () => {
    render(
      <TodoListItem
        todo={mockTodo}
        onToggle={jest.fn()}
        onEdit={jest.fn()}
        onDelete={jest.fn()}
      />
    );
    
    expect(screen.getByText('Test todo')).toBeInTheDocument();
    expect(screen.getByText('Test description')).toBeInTheDocument();
  });
  
  it('calls onToggle when checkbox is clicked', () => {
    const onToggle = jest.fn();
    render(
      <TodoListItem
        todo={mockTodo}
        onToggle={onToggle}
        onEdit={jest.fn()}
        onDelete={jest.fn()}
      />
    );
    
    const checkbox = screen.getByRole('checkbox');
    fireEvent.click(checkbox);
    
    expect(onToggle).toHaveBeenCalledWith('1');
  });
});
```

### Hook Testing

```typescript
// hooks/useTodos.test.ts
import { renderHook, waitFor } from '@testing-library/react';
import { useTodos } from './useTodos';

describe('useTodos', () => {
  it('fetches todos on mount', async () => {
    const { result } = renderHook(() => useTodos());
    
    await waitFor(() => {
      expect(result.current.isLoading).toBe(false);
    });
    
    expect(result.current.todos).toHaveLength(3);
  });
});
```

---

## Accessibility

### ARIA Labels and Roles

```typescript
// Proper accessibility attributes
<button
  aria-label="Delete todo"
  aria-describedby="delete-description"
  onClick={handleDelete}
>
  <TrashIcon />
</button>

<input
  type="checkbox"
  role="checkbox"
  aria-checked={isCompleted}
  aria-label={`Mark "${title}" as ${isCompleted ? 'incomplete' : 'complete'}`}
/>
```

### Keyboard Navigation

```typescript
// Support keyboard shortcuts
useEffect(() => {
  const handleKeyPress = (e: KeyboardEvent) => {
    if (e.ctrlKey && e.key === 'k') {
      e.preventDefault();
      // Open search/command palette
    }
    if (e.key === 'Escape') {
      // Close modal/dialog
    }
  };
  
  window.addEventListener('keydown', handleKeyPress);
  return () => window.removeEventListener('keydown', handleKeyPress);
}, []);
```

---

## Build & Deployment

### Vite Configuration

```typescript
// vite.config.ts
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';
import path from 'path';

export default defineConfig({
  plugins: [react()],
  resolve: {
    alias: {
      '@': path.resolve(__dirname, './src')
    }
  },
  build: {
    rollupOptions: {
      output: {
        manualChunks: {
          'react-vendor': ['react', 'react-dom', 'react-router-dom'],
          'redux-vendor': ['@reduxjs/toolkit', 'react-redux'],
          'ui-vendor': ['framer-motion', '@radix-ui/react-dialog']
        }
      }
    }
  },
  server: {
    proxy: {
      '/api': {
        target: 'http://localhost:3000',
        changeOrigin: true
      },
      '/socket.io': {
        target: 'http://localhost:3000',
        ws: true
      }
    }
  }
});
```

### Environment Variables

```bash
# .env.development
VITE_API_URL=http://localhost:3000
VITE_WS_URL=ws://localhost:3000
VITE_APP_NAME=Todo List App

# .env.production
VITE_API_URL=https://api.todoapp.com
VITE_WS_URL=wss://api.todoapp.com
VITE_APP_NAME=Todo List App
```

---

This frontend architecture provides a solid foundation for building a scalable, maintainable, and performant todo list application with modern React patterns and best practices.
