create table if not exists public.card_rules (
    user_id uuid not null references auth.users(id) on delete cascade,
    card_id text not null,
    rules jsonb not null default '{}'::jsonb check (jsonb_typeof(rules) = 'object'),
    updated_at timestamptz not null default now(),
    constraint card_rules_user_card_key primary key (user_id, card_id)
);

alter table public.card_rules enable row level security;

drop policy if exists card_rules_owner_access on public.card_rules;
create policy card_rules_owner_access
    on public.card_rules
    for all
    to authenticated
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

grant select, insert, update, delete on table public.card_rules to authenticated;

create table if not exists public.cashback_recon (
    user_id uuid not null references auth.users(id) on delete cascade,
    card_id text not null,
    month text not null check (month ~ '^\d{4}-(0[1-9]|1[0-2])$'),
    received numeric,
    updated_at timestamptz not null default now(),
    constraint cashback_recon_user_card_month_key primary key (user_id, card_id, month)
);

alter table public.cashback_recon enable row level security;

drop policy if exists cashback_recon_owner_access on public.cashback_recon;
create policy cashback_recon_owner_access
    on public.cashback_recon
    for all
    to authenticated
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

grant select, insert, update, delete on table public.cashback_recon to authenticated;
