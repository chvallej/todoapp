-- Todo List Application - PostgreSQL Database Schema
-- Version: 1.0.0
-- Description: Complete database schema with indexes, triggers, and constraints

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================================
-- USERS & AUTHENTICATION
-- ============================================================================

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
CREATE INDEX idx_users_is_active ON users(is_active);

COMMENT ON TABLE users IS 'User accounts with authentication credentials';
COMMENT ON COLUMN users.password_hash IS 'bcrypt hashed password';
COMMENT ON COLUMN users.email_verified IS 'Email verification status';

-- Refresh Tokens Table (for JWT rotation)
CREATE TABLE refresh_tokens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token_hash VARCHAR(255) NOT NULL,
  expires_at TIMESTAMP NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  revoked BOOLEAN DEFAULT FALSE,
  revoked_at TIMESTAMP,
  ip_address VARCHAR(45),
  user_agent TEXT
);

CREATE INDEX idx_refresh_tokens_user_id ON refresh_tokens(user_id);
CREATE INDEX idx_refresh_tokens_token_hash ON refresh_tokens(token_hash);
CREATE INDEX idx_refresh_tokens_expires_at ON refresh_tokens(expires_at);
CREATE INDEX idx_refresh_tokens_revoked ON refresh_tokens(revoked);

COMMENT ON TABLE refresh_tokens IS 'JWT refresh tokens for secure token rotation';

-- ============================================================================
-- CATEGORIES & TAGS
-- ============================================================================

-- Categories Table
CREATE TABLE categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name VARCHAR(100) NOT NULL,
  color VARCHAR(7) DEFAULT '#3B82F6',
  icon VARCHAR(50),
  description TEXT,
  position INTEGER DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT unique_user_category_name UNIQUE(user_id, name),
  CONSTRAINT check_color_hex CHECK (color ~ '^#[0-9A-Fa-f]{6}$')
);

CREATE INDEX idx_categories_user_id ON categories(user_id);
CREATE INDEX idx_categories_position ON categories(user_id, position);

COMMENT ON TABLE categories IS 'User-defined categories for organizing todos';
COMMENT ON COLUMN categories.color IS 'Hex color code for category';

-- Tags Table
CREATE TABLE tags (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name VARCHAR(50) NOT NULL,
  color VARCHAR(7) DEFAULT '#6B7280',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT unique_user_tag_name UNIQUE(user_id, name),
  CONSTRAINT check_tag_color_hex CHECK (color ~ '^#[0-9A-Fa-f]{6}$')
);

CREATE INDEX idx_tags_user_id ON tags(user_id);
CREATE INDEX idx_tags_name ON tags(user_id, name);

COMMENT ON TABLE tags IS 'User-defined tags for flexible todo organization';

-- ============================================================================
-- TODOS
-- ============================================================================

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
  parent_id UUID REFERENCES todos(id) ON DELETE CASCADE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT check_completed_at CHECK (
    (is_completed = TRUE AND completed_at IS NOT NULL) OR
    (is_completed = FALSE AND completed_at IS NULL)
  )
);

CREATE INDEX idx_todos_user_id ON todos(user_id);
CREATE INDEX idx_todos_category_id ON todos(category_id);
CREATE INDEX idx_todos_status ON todos(status);
CREATE INDEX idx_todos_priority ON todos(priority);
CREATE INDEX idx_todos_due_date ON todos(due_date);
CREATE INDEX idx_todos_is_completed ON todos(is_completed);
CREATE INDEX idx_todos_user_status ON todos(user_id, status);
CREATE INDEX idx_todos_user_completed ON todos(user_id, is_completed);
CREATE INDEX idx_todos_user_due_date ON todos(user_id, due_date) WHERE due_date IS NOT NULL;
CREATE INDEX idx_todos_position ON todos(user_id, position);
CREATE INDEX idx_todos_parent_id ON todos(parent_id);
CREATE INDEX idx_todos_created_at ON todos(created_at DESC);

COMMENT ON TABLE todos IS 'Main todos table with all task information';
COMMENT ON COLUMN todos.recurrence_rule IS 'iCal RRULE format for recurring todos';
COMMENT ON COLUMN todos.parent_id IS 'For hierarchical todos (sub-todos)';

-- Todo Tags (Many-to-Many)
CREATE TABLE todo_tags (
  todo_id UUID NOT NULL REFERENCES todos(id) ON DELETE CASCADE,
  tag_id UUID NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (todo_id, tag_id)
);

CREATE INDEX idx_todo_tags_todo_id ON todo_tags(todo_id);
CREATE INDEX idx_todo_tags_tag_id ON todo_tags(tag_id);

COMMENT ON TABLE todo_tags IS 'Many-to-many relationship between todos and tags';

-- ============================================================================
-- SUBTASKS
-- ============================================================================

-- Subtasks Table
CREATE TABLE subtasks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  todo_id UUID NOT NULL REFERENCES todos(id) ON DELETE CASCADE,
  title VARCHAR(500) NOT NULL,
  is_completed BOOLEAN DEFAULT FALSE,
  position INTEGER DEFAULT 0,
  completed_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT check_subtask_completed_at CHECK (
    (is_completed = TRUE AND completed_at IS NOT NULL) OR
    (is_completed = FALSE AND completed_at IS NULL)
  )
);

CREATE INDEX idx_subtasks_todo_id ON subtasks(todo_id);
CREATE INDEX idx_subtasks_position ON subtasks(todo_id, position);
CREATE INDEX idx_subtasks_completed ON subtasks(is_completed);

COMMENT ON TABLE subtasks IS 'Subtasks/checklist items for todos';

-- ============================================================================
-- ATTACHMENTS
-- ============================================================================

-- Attachments Table
CREATE TABLE attachments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  todo_id UUID NOT NULL REFERENCES todos(id) ON DELETE CASCADE,
  file_name VARCHAR(255) NOT NULL,
  file_url VARCHAR(500) NOT NULL,
  file_size INTEGER,
  file_type VARCHAR(100),
  uploaded_by UUID REFERENCES users(id) ON DELETE SET NULL,
  uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_attachments_todo_id ON attachments(todo_id);
CREATE INDEX idx_attachments_uploaded_by ON attachments(uploaded_by);

COMMENT ON TABLE attachments IS 'File attachments for todos (stored in S3/cloud storage)';
COMMENT ON COLUMN attachments.file_url IS 'URL to file in cloud storage';

-- ============================================================================
-- COLLABORATION
-- ============================================================================

-- Comments Table (for collaboration)
CREATE TABLE comments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  todo_id UUID NOT NULL REFERENCES todos(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  parent_comment_id UUID REFERENCES comments(id) ON DELETE CASCADE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  is_edited BOOLEAN DEFAULT FALSE
);

CREATE INDEX idx_comments_todo_id ON comments(todo_id);
CREATE INDEX idx_comments_user_id ON comments(user_id);
CREATE INDEX idx_comments_parent_id ON comments(parent_comment_id);
CREATE INDEX idx_comments_created_at ON comments(created_at);

COMMENT ON TABLE comments IS 'Comments on todos for collaboration';
COMMENT ON COLUMN comments.parent_comment_id IS 'For threaded comments/replies';

-- Shared Todos (for collaboration)
CREATE TABLE shared_todos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  todo_id UUID NOT NULL REFERENCES todos(id) ON DELETE CASCADE,
  shared_with_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  permission VARCHAR(10) DEFAULT 'view' CHECK (permission IN ('view', 'edit', 'admin')),
  shared_by_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  shared_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT unique_todo_shared_user UNIQUE(todo_id, shared_with_user_id)
);

CREATE INDEX idx_shared_todos_todo_id ON shared_todos(todo_id);
CREATE INDEX idx_shared_todos_shared_with ON shared_todos(shared_with_user_id);
CREATE INDEX idx_shared_todos_shared_by ON shared_todos(shared_by_user_id);

COMMENT ON TABLE shared_todos IS 'Shared access control for collaborative todos';

-- ============================================================================
-- USER PREFERENCES & SETTINGS
-- ============================================================================

-- User Preferences Table
CREATE TABLE user_preferences (
  user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  theme VARCHAR(10) DEFAULT 'light' CHECK (theme IN ('light', 'dark', 'auto')),
  language VARCHAR(10) DEFAULT 'en',
  timezone VARCHAR(50) DEFAULT 'UTC',
  date_format VARCHAR(20) DEFAULT 'MM/DD/YYYY',
  time_format VARCHAR(10) DEFAULT '12h' CHECK (time_format IN ('12h', '24h')),
  first_day_of_week INTEGER DEFAULT 0 CHECK (first_day_of_week BETWEEN 0 AND 6),
  notifications_enabled BOOLEAN DEFAULT TRUE,
  email_notifications BOOLEAN DEFAULT TRUE,
  push_notifications BOOLEAN DEFAULT FALSE,
  reminder_default_time INTEGER DEFAULT 15,
  default_category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
  default_priority VARCHAR(10) DEFAULT 'medium' CHECK (default_priority IN ('low', 'medium', 'high', 'urgent')),
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE user_preferences IS 'User-specific preferences and settings';
COMMENT ON COLUMN user_preferences.first_day_of_week IS '0=Sunday, 1=Monday, etc.';
COMMENT ON COLUMN user_preferences.reminder_default_time IS 'Minutes before due date';

-- ============================================================================
-- ACTIVITY LOG & AUDIT
-- ============================================================================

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
CREATE INDEX idx_activity_logs_action ON activity_logs(action);
CREATE INDEX idx_activity_logs_created_at ON activity_logs(created_at DESC);
CREATE INDEX idx_activity_logs_entity ON activity_logs(entity_type, entity_id);

COMMENT ON TABLE activity_logs IS 'Audit trail for all user actions';
COMMENT ON COLUMN activity_logs.changes IS 'JSON diff of changes made';

-- ============================================================================
-- NOTIFICATIONS
-- ============================================================================

-- Notifications Table
CREATE TABLE notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  todo_id UUID REFERENCES todos(id) ON DELETE CASCADE,
  type VARCHAR(50) NOT NULL,
  title VARCHAR(255) NOT NULL,
  message TEXT,
  is_read BOOLEAN DEFAULT FALSE,
  read_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  metadata JSONB
);

CREATE INDEX idx_notifications_user_id ON notifications(user_id);
CREATE INDEX idx_notifications_is_read ON notifications(user_id, is_read);
CREATE INDEX idx_notifications_created_at ON notifications(created_at DESC);
CREATE INDEX idx_notifications_todo_id ON notifications(todo_id);

COMMENT ON TABLE notifications IS 'In-app notifications for users';
COMMENT ON COLUMN notifications.metadata IS 'Additional notification data';

-- ============================================================================
-- TRIGGERS
-- ============================================================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
   NEW.updated_at = CURRENT_TIMESTAMP;
   RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply updated_at trigger to relevant tables
CREATE TRIGGER update_users_updated_at 
  BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_categories_updated_at 
  BEFORE UPDATE ON categories
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_todos_updated_at 
  BEFORE UPDATE ON todos
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_subtasks_updated_at 
  BEFORE UPDATE ON subtasks
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_comments_updated_at 
  BEFORE UPDATE ON comments
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_user_preferences_updated_at 
  BEFORE UPDATE ON user_preferences
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Function to auto-complete todo when all subtasks are completed
CREATE OR REPLACE FUNCTION check_todo_completion()
RETURNS TRIGGER AS $$
DECLARE
  total_subtasks INTEGER;
  completed_subtasks INTEGER;
BEGIN
  IF TG_OP = 'UPDATE' OR TG_OP = 'INSERT' THEN
    SELECT COUNT(*), COUNT(CASE WHEN is_completed = TRUE THEN 1 END)
    INTO total_subtasks, completed_subtasks
    FROM subtasks
    WHERE todo_id = NEW.todo_id;
    
    IF total_subtasks > 0 AND total_subtasks = completed_subtasks THEN
      UPDATE todos 
      SET is_completed = TRUE, 
          completed_at = CURRENT_TIMESTAMP,
          status = 'completed'
      WHERE id = NEW.todo_id AND is_completed = FALSE;
    END IF;
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_check_todo_completion
  AFTER INSERT OR UPDATE ON subtasks
  FOR EACH ROW EXECUTE FUNCTION check_todo_completion();

-- Function to set completed_at when is_completed changes
CREATE OR REPLACE FUNCTION set_completed_at()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.is_completed = TRUE AND OLD.is_completed = FALSE THEN
    NEW.completed_at = CURRENT_TIMESTAMP;
  ELSIF NEW.is_completed = FALSE AND OLD.is_completed = TRUE THEN
    NEW.completed_at = NULL;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_set_todo_completed_at
  BEFORE UPDATE ON todos
  FOR EACH ROW EXECUTE FUNCTION set_completed_at();

CREATE TRIGGER trigger_set_subtask_completed_at
  BEFORE UPDATE ON subtasks
  FOR EACH ROW EXECUTE FUNCTION set_completed_at();

-- ============================================================================
-- VIEWS
-- ============================================================================

-- View for todo statistics per user
CREATE OR REPLACE VIEW user_todo_stats AS
SELECT 
  user_id,
  COUNT(*) as total_todos,
  COUNT(CASE WHEN is_completed = TRUE THEN 1 END) as completed_todos,
  COUNT(CASE WHEN is_completed = FALSE THEN 1 END) as pending_todos,
  COUNT(CASE WHEN due_date < CURRENT_TIMESTAMP AND is_completed = FALSE THEN 1 END) as overdue_todos,
  COUNT(CASE WHEN priority = 'urgent' AND is_completed = FALSE THEN 1 END) as urgent_todos
FROM todos
WHERE status != 'archived'
GROUP BY user_id;

COMMENT ON VIEW user_todo_stats IS 'Aggregated statistics for each user';

-- View for today's todos
CREATE OR REPLACE VIEW todays_todos AS
SELECT 
  t.*,
  u.username,
  c.name as category_name,
  c.color as category_color
FROM todos t
JOIN users u ON t.user_id = u.id
LEFT JOIN categories c ON t.category_id = c.id
WHERE DATE(t.due_date) = CURRENT_DATE
  AND t.is_completed = FALSE
  AND t.status != 'archived'
ORDER BY t.priority DESC, t.due_date ASC;

COMMENT ON VIEW todays_todos IS 'All incomplete todos due today';

-- ============================================================================
-- INITIAL DATA (Optional)
-- ============================================================================

-- Function to create default preferences for new users
CREATE OR REPLACE FUNCTION create_default_preferences()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO user_preferences (user_id)
  VALUES (NEW.id);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_create_default_preferences
  AFTER INSERT ON users
  FOR EACH ROW EXECUTE FUNCTION create_default_preferences();

-- ============================================================================
-- CLEANUP & MAINTENANCE
-- ============================================================================

-- Function to delete expired refresh tokens
CREATE OR REPLACE FUNCTION cleanup_expired_tokens()
RETURNS INTEGER AS $$
DECLARE
  deleted_count INTEGER;
BEGIN
  DELETE FROM refresh_tokens
  WHERE expires_at < CURRENT_TIMESTAMP
     OR (revoked = TRUE AND revoked_at < CURRENT_TIMESTAMP - INTERVAL '30 days');
  
  GET DIAGNOSTICS deleted_count = ROW_COUNT;
  RETURN deleted_count;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION cleanup_expired_tokens IS 'Clean up expired and old revoked tokens (run via cron job)';

-- Function to archive old completed todos
CREATE OR REPLACE FUNCTION archive_old_completed_todos(days_old INTEGER DEFAULT 90)
RETURNS INTEGER AS $$
DECLARE
  archived_count INTEGER;
BEGIN
  UPDATE todos
  SET status = 'archived'
  WHERE is_completed = TRUE
    AND completed_at < CURRENT_TIMESTAMP - (days_old || ' days')::INTERVAL
    AND status != 'archived';
  
  GET DIAGNOSTICS archived_count = ROW_COUNT;
  RETURN archived_count;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION archive_old_completed_todos IS 'Archive completed todos older than specified days';
