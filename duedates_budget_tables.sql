create table if not exists public.budgets (
    user_id uuid not null references auth.users(id) on delete cascade,
    month text not null check (month ~ '^\d{4}-(0[1-9]|1[0-2])$'),
    category text not null check (length(btrim(category)) > 0),
    amount numeric not null check (amount > 0),
    constraint budgets_user_month_category_key unique (user_id, month, category)
);

alter table public.budgets enable row level security;

drop policy if exists budgets_owner_access on public.budgets;
create policy budgets_owner_access
    on public.budgets
    for all
    to authenticated
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

grant select, insert, update, delete on table public.budgets to authenticated;
