-- Norix Corridor / Supabase database + storage setup
-- 在 Supabase SQL Editor 中执行。

create table if not exists public.files (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  path text not null,
  name text not null,
  size bigint not null,
  mime text not null default 'application/octet-stream',
  created_at timestamptz not null default now()
);

alter table public.files enable row level security;

create policy "users can read own file metadata"
on public.files for select
using (auth.uid() = owner_id);

create policy "users can insert own file metadata"
on public.files for insert
with check (auth.uid() = owner_id);

create policy "users can delete own file metadata"
on public.files for delete
using (auth.uid() = owner_id);

-- Storage:
-- 1. Dashboard -> Storage -> New bucket -> 创建名为 user-files 的 bucket。
-- 2. 建议先保持 private，不要做公开桶。
-- 3. Storage policies 可按下方规则限制到自己的 UUID 目录。
--
-- 注意：具体 Storage policy 的 UI/SQL 写法会随 Supabase 版本变化。
-- 核心规则必须是：
--   authenticated 用户只能访问 storage.objects.name 以 auth.uid() || '/' 开头的对象。
