-- Enable RLS
alter default privileges in schema public grant all on tables to postgres, anon, authenticated, service_role;

-- PROFILES
create table public.profiles (
  user_id uuid references auth.users(id) primary key,
  name text,
  email text,
  photo_url text,
  height integer,
  weight integer,
  age integer,
  gender text,
  experience text,
  goal text,
  streak integer default 0,
  total_workouts integer default 0,
  total_calories integer default 0,
  subscription_status text default 'free',
  created_at timestamp with time zone default now()
);

alter table public.profiles enable row level security;

create policy "Public profiles are viewable by everyone."
  on profiles for select
  using ( true );

create policy "Users can insert their own profile."
  on profiles for insert
  with check ( auth.uid() = user_id );

create policy "Users can update own profile."
  on profiles for update
  using ( auth.uid() = user_id );

-- WORKOUTS
create table public.workouts (
  workout_id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) not null,
  workout_name text,
  calories integer,
  duration integer,
  exercises jsonb, -- Stores the list of exercises
  completed boolean default false,
  created_at timestamp with time zone default now()
);

alter table public.workouts enable row level security;

create policy "Users can view own workouts."
  on workouts for select
  using ( auth.uid() = user_id );

create policy "Users can insert own workouts."
  on workouts for insert
  with check ( auth.uid() = user_id );

create policy "Users can update own workouts."
  on workouts for update
  using ( auth.uid() = user_id );

-- POSTS
create table public.posts (
  post_id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) not null,
  caption text,
  image_url text,
  likes_count integer default 0,
  comments_count integer default 0,
  created_at timestamp with time zone default now()
);

alter table public.posts enable row level security;

create policy "Posts are viewable by everyone."
  on posts for select
  using ( true );

create policy "Users can insert own posts."
  on posts for insert
  with check ( auth.uid() = user_id );

-- LEADERBOARD
create table public.leaderboard (
  user_id uuid references auth.users(id) primary key,
  rank integer,
  score integer, -- Calculated based on workouts/calories
  updated_at timestamp with time zone default now()
);

alter table public.leaderboard enable row level security;

create policy "Leaderboard is viewable by everyone."
  on leaderboard for select
  using ( true );

-- SUBSCRIPTIONS (For Webhook)
create table public.subscriptions (
  user_id uuid references auth.users(id) primary key,
  subscription_status text check (subscription_status in ('free', 'pro')),
  subscription_plan text,
  start_date timestamp with time zone,
  end_date timestamp with time zone,
  updated_at timestamp with time zone default now()
);

alter table public.subscriptions enable row level security;

create policy "Users can view own subscription."
  on subscriptions for select
  using ( auth.uid() = user_id );

-- STORAGE BUCKETS
insert into storage.buckets (id, name, public) values ('posts', 'posts', true);
insert into storage.buckets (id, name, public) values ('avatars', 'avatars', true);

create policy "Public Access to Posts"
  on storage.objects for select
  using ( bucket_id = 'posts' );

create policy "Authenticated Users can upload Posts"
  on storage.objects for insert
  with check ( bucket_id = 'posts' and auth.role() = 'authenticated' );

create policy "Public Access to Avatars"
  on storage.objects for select
  using ( bucket_id = 'avatars' );

create policy "Authenticated Users can upload Avatars"
  on storage.objects for insert
  with check ( bucket_id = 'avatars' and auth.role() = 'authenticated' );
