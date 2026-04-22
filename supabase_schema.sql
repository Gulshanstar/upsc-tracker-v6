-- Create custom profiles table
CREATE TABLE public.profiles (
  id uuid references auth.users on delete cascade not null primary key,
  full_name text,
  target_year int,
  optional_1 text,
  optional_2 text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Turn on Row Level Security
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Allow users to read and update their own profile
CREATE POLICY "Users can view own profile" ON public.profiles FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can insert own profile" ON public.profiles FOR INSERT WITH CHECK (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON public.profiles FOR UPDATE USING (auth.uid() = id);

-- Create syllabus table
CREATE TABLE public.syllabus (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users on delete cascade, -- null if it's a global/standard syllabus topic
  paper_name text not null, -- e.g., 'GS1', 'GS2', 'Optional 1'
  topic_name text not null,
  subtopic_name text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

ALTER TABLE public.syllabus ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can read global and own syllabus" ON public.syllabus FOR SELECT USING (user_id IS NULL OR user_id = auth.uid());
CREATE POLICY "Users can insert own syllabus" ON public.syllabus FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Create study logs table
CREATE TABLE public.study_logs (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users on delete cascade not null,
  date date not null,
  shift_name text not null, -- e.g., 'Morning', 'Afternoon', 'Evening'
  topic_id uuid references public.syllabus(id) on delete cascade not null,
  percentage_completed int not null default 0,
  -- We don't use stored generated columns to keep it simple, we can compute it on frontend or save explicitly
  is_completed boolean default false,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

ALTER TABLE public.study_logs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own study logs" ON public.study_logs FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own study logs" ON public.study_logs FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own study logs" ON public.study_logs FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete own study logs" ON public.study_logs FOR DELETE USING (auth.uid() = user_id);

-- Create revisions table
CREATE TABLE public.revisions (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users on delete cascade not null,
  topic_id uuid references public.syllabus(id) on delete cascade not null,
  revision_count int default 0 not null,
  last_revision_date timestamp with time zone,
  next_revision_date timestamp with time zone not null,
  status text not null default 'pending', -- 'pending', 'completed', 'overdue'
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

ALTER TABLE public.revisions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own revisions" ON public.revisions FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own revisions" ON public.revisions FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own revisions" ON public.revisions FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete own revisions" ON public.revisions FOR DELETE USING (auth.uid() = user_id);
