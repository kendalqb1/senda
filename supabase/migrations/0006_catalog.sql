-- Senda — Catálogo (categorías, restaurantes, menú, opciones).
-- Lectura PÚBLICA (anon + authenticated). La escritura la maneja la tienda
-- por service_role / panel admin (no hay políticas de write para usuarios).
-- Cómo aplicarla: Supabase → SQL Editor → pegá todo → Run. Idempotente.

-- ============================ TABLAS =====================================
create table if not exists public.categories (
  id         text primary key,
  name       text not null,
  icon       text not null default 'restaurant',
  sort_order int not null default 0
);

create table if not exists public.restaurants (
  id              text primary key,
  name            text not null,
  image_url       text not null default '',
  tags            text[] not null default '{}',
  rating          numeric(2, 1) not null default 0,
  rating_count    int not null default 0,
  eta_min         int not null default 20,
  eta_max         int not null default 40,
  distance_km     numeric(4, 1) not null default 0,
  price_level     text not null default '₡₡',
  is_open         boolean not null default true,
  delivery_fee    int not null default 1000,
  payment_methods text[] not null default '{cash,sinpe}',
  sinpe_number    text,
  sort_order      int not null default 0,
  created_at      timestamptz not null default now()
);

create table if not exists public.menu_sections (
  id            text primary key,
  restaurant_id text not null references public.restaurants (id) on delete cascade,
  name          text not null,
  sort_order    int not null default 0
);

create table if not exists public.products (
  id            text primary key,
  section_id    text not null references public.menu_sections (id) on delete cascade,
  restaurant_id text not null references public.restaurants (id) on delete cascade,
  name          text not null,
  description   text not null default '',
  price         int not null,
  image_url     text not null default '',
  available     boolean not null default true,
  sort_order    int not null default 0
);

create table if not exists public.product_options (
  id         text primary key,
  product_id text not null references public.products (id) on delete cascade,
  name       text not null,
  multi      boolean not null default false,
  required   boolean not null default false,
  sort_order int not null default 0
);

create table if not exists public.option_choices (
  id          text primary key,
  option_id   text not null references public.product_options (id) on delete cascade,
  label       text not null,
  price_delta int not null default 0,
  sort_order  int not null default 0
);

-- ======================== ÍNDICES EN FKs =================================
create index if not exists menu_sections_restaurant_id_idx on public.menu_sections (restaurant_id);
create index if not exists products_section_id_idx on public.products (section_id);
create index if not exists products_restaurant_id_idx on public.products (restaurant_id);
create index if not exists product_options_product_id_idx on public.product_options (product_id);
create index if not exists option_choices_option_id_idx on public.option_choices (option_id);

-- ===================== RLS: lectura pública ==============================
do $$
declare t text;
begin
  foreach t in array array[
    'categories','restaurants','menu_sections','products','product_options','option_choices'
  ] loop
    execute format('grant select on public.%I to anon, authenticated', t);
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists %I_public_read on public.%I', t, t);
    execute format(
      'create policy %I_public_read on public.%I for select to anon, authenticated using (true)',
      t, t);
  end loop;
end $$;

-- ============================ SEED =======================================
-- Categorías
insert into public.categories (id, name, icon, sort_order) values
  ('cafe','Café','coffee',1),
  ('casados','Casados','rice_bowl',2),
  ('pizza','Pizza','pizza',3),
  ('pollo','Pollo','lunch',4),
  ('postres','Postres','cake',5),
  ('saludable','Saludable','eco',6),
  ('desayuno','Desayuno','egg',7)
on conflict (id) do nothing;

-- Restaurantes
insert into public.restaurants
  (id,name,image_url,tags,rating,rating_count,eta_min,eta_max,distance_km,price_level,is_open,delivery_fee,payment_methods,sinpe_number,sort_order)
values
  ('cumbre','Soda La Cumbre','https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800&q=80',
    array['Casados','Típico','Café'],4.8,120,25,35,1.2,'₡₡',true,1000,array['cash','sinpe','card'],'8888-1234',1),
  ('tarrazu','Café Tarrazú','https://images.unsplash.com/photo-1442512595331-e89e73853f31?w=800&q=80',
    array['Café','Desayuno','Postres'],4.9,210,15,25,0.6,'₡₡',true,1000,array['sinpe','card'],'8777-5566',2),
  ('pizzamonte','Pizza del Monte','https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800&q=80',
    array['Pizza','Italiana'],4.6,88,30,45,2.1,'₡₡₡',true,1000,array['cash','sinpe'],null,3),
  ('pollodota','Pollo Dota','https://images.unsplash.com/photo-1626645738196-c2a7c87a8f58?w=800&q=80',
    array['Pollo','Familiar'],4.5,64,20,30,1.8,'₡₡',true,1000,array['cash','sinpe'],null,4),
  ('verde','Verde Cafetal','https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=800&q=80',
    array['Saludable','Bowls'],4.7,95,25,40,1.4,'₡₡',false,1000,array['cash','sinpe'],null,5)
on conflict (id) do nothing;

-- Menú de Soda La Cumbre
insert into public.menu_sections (id, restaurant_id, name, sort_order) values
  ('cumbre-casados','cumbre','Casados',1),
  ('cumbre-cafe','cumbre','Café de altura',2)
on conflict (id) do nothing;

insert into public.products (id,section_id,restaurant_id,name,description,price,image_url,sort_order) values
  ('c1','cumbre-casados','cumbre','Casado de pollo',
    'Arroz, frijoles, ensalada, plátano maduro y pollo a la plancha',3300,
    'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?w=300&q=80',1),
  ('c2','cumbre-casados','cumbre','Casado de res',
    'Bistec encebollado con guarniciones del día',3800,
    'https://images.unsplash.com/photo-1432139555190-58524dae6a55?w=300&q=80',2),
  ('k1','cumbre-cafe','cumbre','Café chorreado','Grano de Tarrazú, recién pasado',1200,
    'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=300&q=80',1),
  ('k2','cumbre-cafe','cumbre','Capuchino','Espresso doble con leche espumada',1800,
    'https://images.unsplash.com/photo-1572442388796-11668a67e53d?w=300&q=80',2)
on conflict (id) do nothing;

insert into public.product_options (id,product_id,name,multi,required,sort_order) values
  ('c1-tamano','c1','Tamaño',false,true,1),
  ('c1-agregados','c1','Agregados',true,false,2),
  ('c2-termino','c2','Término de la carne',false,true,1)
on conflict (id) do nothing;

insert into public.option_choices (id,option_id,label,price_delta,sort_order) values
  ('c1-tamano-normal','c1-tamano','Normal',0,1),
  ('c1-tamano-grande','c1-tamano','Grande',800,2),
  ('c1-agregados-aguacate','c1-agregados','Aguacate',500,1),
  ('c1-agregados-platano','c1-agregados','Plátano extra',400,2),
  ('c1-agregados-tortillas','c1-agregados','Tortillas',300,3),
  ('c2-termino-34','c2-termino','Tres cuartos',0,1),
  ('c2-termino-bien','c2-termino','Bien cocida',0,2)
on conflict (id) do nothing;
