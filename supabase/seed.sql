-- Starting data. Run once after the migration (Supabase SQL editor or
-- `supabase db reset` locally). Edit prices/menu later from the dashboard;
-- the app picks up changes without an update.

insert into public.app_settings (id, shipping_fee) values (1, 10000)
on conflict (id) do update set shipping_fee = excluded.shipping_fee;

insert into public.menu_items (id, name, description, price, rating, image_path, sort_order) values
  ('salmon-sushi', 'Salmon Sushi',
   'Delicate slices of fresh Atlantic salmon drape elegantly over a pillow of perfectly seasoned sushi rice. Its vibrant hue and buttery texture promise an exquisite melt-in-your-mouth experience, paired with a whisper of wasabi and a side of traditional pickled ginger.',
   45000, 4.9, 'lib/Front-end/images/salmon_sushi.png', 1),
  ('tuna', 'Tuna',
   'Rich, ruby-red tuna sliced fresh and laid over hand-pressed sushi rice. Clean, meaty and lightly sweet, it is a timeless classic that lets the quality of the fish speak for itself.',
   50000, 4.8, 'lib/Front-end/images/tuna.png', 2),
  ('salmon-eggs', 'Salmon Eggs',
   'Glistening ikura pearls crowned on crisp nori and seasoned rice. Each bite bursts with a briny, savory flavor of the sea.',
   55000, 4.7, 'lib/Front-end/images/salmon_eggs.png', 3),
  ('sushi-platter', 'Sushi Platter',
   'A generous assortment of our chef''s favorite nigiri and rolls, perfect for sharing or for when you simply cannot choose just one.',
   120000, 4.9, 'lib/Front-end/images/many_sushi.png', 4)
on conflict (id) do nothing;

-- The promo shown on the home banner. Each user can use it once.
insert into public.vouchers (code, percent, valid_until) values
  ('TOKYO32', 32, now() + interval '90 days')
on conflict (code) do nothing;
