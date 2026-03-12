-- zenith/schema.sql
-- Run this in your Supabase SQL Editor

-- 1. Profiles (auto-created on signup)
CREATE TABLE IF NOT EXISTS public.profiles (
  id uuid PRIMARY KEY REFERENCES auth.users ON DELETE CASCADE,
  email text NOT NULL,
  created_at timestamptz DEFAULT now()
);

-- 2. Tasks
CREATE TABLE IF NOT EXISTS public.tasks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  title text NOT NULL,
  priority text CHECK (priority IN ('high', 'medium', 'low')) DEFAULT 'medium',
  completed boolean DEFAULT false,
  due_date timestamptz,
  created_at timestamptz DEFAULT now()
);

-- 3. Focus Sessions
CREATE TABLE IF NOT EXISTS public.focus_sessions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  goal text,
  duration_minutes integer NOT NULL,
  completed boolean DEFAULT false,
  started_at timestamptz DEFAULT now(),
  ended_at timestamptz
);

-- 4. Habits
CREATE TABLE IF NOT EXISTS public.habits (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  name text NOT NULL,
  emoji text,
  color text,
  current_streak integer DEFAULT 0,
  longest_streak integer DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

-- 5. Habit Logs
CREATE TABLE IF NOT EXISTS public.habit_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  habit_id uuid NOT NULL REFERENCES public.habits(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  completed_date date NOT NULL DEFAULT CURRENT_DATE,
  created_at timestamptz DEFAULT now(),
  UNIQUE(habit_id, completed_date)
);

-- 6. Notes
CREATE TABLE IF NOT EXISTS public.notes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  content text NOT NULL,
  tags text[] DEFAULT '{}',
  linked_task_id uuid REFERENCES public.tasks(id) ON DELETE SET NULL,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- 7. Block Rules
CREATE TABLE IF NOT EXISTS public.block_rules (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  target_type text CHECK (target_type IN ('app', 'feature', 'website')) NOT NULL,
  target_identifier text NOT NULL,
  label text,
  is_active boolean DEFAULT true,
  schedule_start time,
  schedule_end time,
  days_active text[] DEFAULT '{}',
  created_at timestamptz DEFAULT now()
);

-- 8. Block Logs
CREATE TABLE IF NOT EXISTS public.block_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  rule_id uuid NOT NULL REFERENCES public.block_rules(id) ON DELETE CASCADE,
  blocked_at timestamptz DEFAULT now(),
  platform text NOT NULL
);

-- ─── AUTH TRIGGER ────────────────────────────────────────────────────────────

-- This function automatically creates a profile entry when a user signs up.
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.profiles (id, email)
  VALUES (new.id, new.email);
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger the function every time a user is created in auth.users
CREATE OR REPLACE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ─── RLS POLICIES (Row Level Security) ──────────────────────────────────────

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.focus_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.habits ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.habit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.block_rules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.block_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own profile" ON public.profiles FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can update their own profile" ON public.profiles FOR UPDATE USING (auth.uid() = id);

-- Universal policy for owner access
-- (Substituting 'table_name' for brevity in thought, but writing explicitly here)

CREATE POLICY "Tasks owner access" ON public.tasks FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Focus sessions owner access" ON public.focus_sessions FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Habits owner access" ON public.habits FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Habit logs owner access" ON public.habit_logs FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Notes owner access" ON public.notes FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Block rules owner access" ON public.block_rules FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Block logs owner access" ON public.block_logs FOR ALL USING (auth.uid() = user_id);
