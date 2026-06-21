-- Migration 003: Auth trigger
-- On sign-up, atomically create a restaurant row and a profile row.
-- The frontend must pass { restaurant_name: "..." } in signUp options.data.

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  new_restaurant_id uuid;
begin
  -- Create the restaurant
  insert into public.restaurants (name, owner_id)
  values (
    coalesce(new.raw_user_meta_data->>'restaurant_name', 'My Restaurant'),
    new.id
  )
  returning id into new_restaurant_id;

  -- Create the profile linked to it
  insert into public.profiles (id, full_name, restaurant_id)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    new_restaurant_id
  );

  return new;
end;
$$;

-- Drop if already exists (idempotent)
drop trigger if exists on_auth_user_created on auth.users;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
