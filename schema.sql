-- DomainSouq initial Supabase schema
-- Run in Supabase Dashboard > SQL Editor.
-- IMPORTANT: This schema is a starting point. Review security policies before handling real users or money.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.domains (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references auth.users(id) on delete cascade,
  domain_name text not null unique,
  price numeric(12,2) not null check (price > 0),
  currency text not null default 'USD' check (currency in ('USD','LYD')),
  description text,
  status text not null default 'pending' check (status in ('pending','approved','rejected','sold','suspended')),
  verification_status text not null default 'unverified' check (verification_status in ('unverified','pending','verified','failed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  domain_id uuid not null references public.domains(id),
  buyer_id uuid not null references auth.users(id),
  seller_id uuid not null references auth.users(id),
  agreed_price numeric(12,2) not null check (agreed_price > 0),
  currency text not null check (currency in ('USD','LYD')),
  commission_rate numeric(5,2) not null default 10 check (commission_rate >= 0 and commission_rate <= 30),
  status text not null default 'requested' check (status in ('requested','payment_pending','paid_confirmed','transfer_pending','completed','cancelled','disputed')),
  created_at timestamptz not null default now()
);

create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  provider text,
  provider_reference text,
  amount numeric(12,2) not null check (amount > 0),
  currency text not null check (currency in ('USD','LYD')),
  status text not null default 'unverified' check (status in ('unverified','verified','failed','refunded')),
  created_at timestamptz not null default now()
);

create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references auth.users(id),
  domain_id uuid references public.domains(id),
  reason text not null,
  status text not null default 'open' check (status in ('open','reviewing','resolved','dismissed')),
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.domains enable row level security;
alter table public.orders enable row level security;
alter table public.payments enable row level security;
alter table public.reports enable row level security;

-- Profiles: a user can read and edit their own profile.
create policy "profile read own" on public.profiles for select using (auth.uid() = id);
create policy "profile insert own" on public.profiles for insert with check (auth.uid() = id);
create policy "profile update own" on public.profiles for update using (auth.uid() = id);

-- Public can view approved domains. Sellers can view their own listings.
create policy "approved domains public read" on public.domains for select using (status = 'approved' or auth.uid() = seller_id);
create policy "seller create domain" on public.domains for insert with check (auth.uid() = seller_id);
create policy "seller update own pending domain" on public.domains for update using (auth.uid() = seller_id and status in ('pending','rejected')) with check (auth.uid() = seller_id);
create policy "seller delete own pending domain" on public.domains for delete using (auth.uid() = seller_id and status in ('pending','rejected'));

-- Buyers and sellers can see their own orders. Users may create a request for an approved domain.
create policy "order parties read" on public.orders for select using (auth.uid() = buyer_id or auth.uid() = seller_id);
create policy "buyer create order" on public.orders for insert with check (
  auth.uid() = buyer_id and exists (
    select 1 from public.domains d where d.id = domain_id and d.status = 'approved' and d.seller_id = seller_id
  )
);

-- Payment records are not writable by ordinary clients; verify payments on trusted server/admin tooling.
create policy "payment parties read" on public.payments for select using (
  exists (select 1 from public.orders o where o.id = order_id and (o.buyer_id = auth.uid() or o.seller_id = auth.uid()))
);

create policy "reporter create report" on public.reports for insert with check (auth.uid() = reporter_id);
create policy "reporter read own reports" on public.reports for select using (auth.uid() = reporter_id);

-- NOTE: Do not add a client-side policy that lets users mark their own payment as verified,
-- complete an order, change commission, or approve their own listing.
-- Admin moderation and payment verification must run through a trusted backend.
