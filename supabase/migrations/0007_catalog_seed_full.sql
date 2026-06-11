-- Senda — Seed completo de menús (≥10 ítems por restaurante).
-- Idempotente: on conflict do nothing. Correr después de 0006_catalog.sql.
-- Imágenes reutilizan URLs de Unsplash ya probadas (por tipo de plato).

-- ======================= SECCIONES NUEVAS ===============================
insert into public.menu_sections (id, restaurant_id, name, sort_order) values
  -- Soda La Cumbre (ya tiene casados y café)
  ('cumbre-desayunos','cumbre','Desayunos',3),
  ('cumbre-postres','cumbre','Postres',4),
  ('cumbre-bebidas','cumbre','Bebidas',5),
  -- Café Tarrazú
  ('tarrazu-cafes','tarrazu','Cafés',1),
  ('tarrazu-desayunos','tarrazu','Desayunos',2),
  ('tarrazu-postres','tarrazu','Postres',3),
  -- Pizza del Monte
  ('pizza-pizzas','pizzamonte','Pizzas',1),
  ('pizza-entradas','pizzamonte','Entradas',2),
  ('pizza-bebidas','pizzamonte','Bebidas',3),
  -- Pollo Dota
  ('pollo-pollo','pollodota','Pollo',1),
  ('pollo-combos','pollodota','Combos',2),
  ('pollo-acomp','pollodota','Acompañamientos',3),
  -- Verde Cafetal
  ('verde-bowls','verde','Bowls',1),
  ('verde-ensaladas','verde','Ensaladas',2),
  ('verde-smoothies','verde','Smoothies',3),
  ('verde-wraps','verde','Wraps',4)
on conflict (id) do nothing;

-- ============================ PRODUCTOS =================================
-- Soda La Cumbre (extra)
insert into public.products (id,section_id,restaurant_id,name,description,price,image_url,sort_order) values
  ('cu12','cumbre-casados','cumbre','Casado de pescado','Filete de tilapia con arroz, frijoles y ensalada',4200,'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?w=300&q=80',3),
  ('cu5','cumbre-desayunos','cumbre','Gallo pinto con huevos','Pinto con natilla, huevos y tortilla',1800,'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?w=300&q=80',1),
  ('cu6','cumbre-desayunos','cumbre','Huevos rancheros','Sobre tortilla con salsa y frijoles',2200,'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?w=300&q=80',2),
  ('cu7','cumbre-desayunos','cumbre','Tortilla de queso','Hecha a mano con queso Turrialba',1500,'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?w=300&q=80',3),
  ('cu8','cumbre-postres','cumbre','Tres leches','Bizcocho bañado en tres leches',1600,'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=300&q=80',1),
  ('cu9','cumbre-postres','cumbre','Flan casero','Flan de la casa con caramelo',1400,'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=300&q=80',2),
  ('cu10','cumbre-bebidas','cumbre','Fresco natural','Cas, mora o tamarindo',900,'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=300&q=80',1),
  ('cu11','cumbre-bebidas','cumbre','Agua dulce','Bebida caliente de tapa de dulce',700,'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=300&q=80',2)
on conflict (id) do nothing;

-- Café Tarrazú
insert into public.products (id,section_id,restaurant_id,name,description,price,image_url,sort_order) values
  ('tz1','tarrazu-cafes','tarrazu','Espresso','Shot de Tarrazú',1100,'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=300&q=80',1),
  ('tz2','tarrazu-cafes','tarrazu','Americano','Espresso con agua caliente',1200,'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=300&q=80',2),
  ('tz3','tarrazu-cafes','tarrazu','Latte','Espresso con leche cremosa',1900,'https://images.unsplash.com/photo-1572442388796-11668a67e53d?w=300&q=80',3),
  ('tz4','tarrazu-cafes','tarrazu','Mocha','Café con chocolate',2100,'https://images.unsplash.com/photo-1572442388796-11668a67e53d?w=300&q=80',4),
  ('tz5','tarrazu-cafes','tarrazu','Cortado','Espresso cortado con leche',1300,'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=300&q=80',5),
  ('tz6','tarrazu-desayunos','tarrazu','Tostadas francesas','Con miel y frutas de estación',2400,'https://images.unsplash.com/photo-1442512595331-e89e73853f31?w=300&q=80',1),
  ('tz7','tarrazu-desayunos','tarrazu','Bowl de frutas','Frutas frescas y granola',2200,'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=300&q=80',2),
  ('tz8','tarrazu-desayunos','tarrazu','Croissant jamón y queso','Horneado del día',2300,'https://images.unsplash.com/photo-1442512595331-e89e73853f31?w=300&q=80',3),
  ('tz9','tarrazu-postres','tarrazu','Cheesecake de café','Con base de galleta',2600,'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=300&q=80',1),
  ('tz10','tarrazu-postres','tarrazu','Brownie','Brownie tibio de chocolate',1700,'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=300&q=80',2),
  ('tz11','tarrazu-postres','tarrazu','Pie de limón','Clásico pie de limón',1800,'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=300&q=80',3)
on conflict (id) do nothing;

-- Pizza del Monte
insert into public.products (id,section_id,restaurant_id,name,description,price,image_url,sort_order) values
  ('pm1','pizza-pizzas','pizzamonte','Margarita','Tomate, mozzarella y albahaca',5500,'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=300&q=80',1),
  ('pm2','pizza-pizzas','pizzamonte','Pepperoni','Doble pepperoni',6200,'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=300&q=80',2),
  ('pm3','pizza-pizzas','pizzamonte','Cuatro quesos','Mozzarella, parmesano, gorgonzola y provolone',6800,'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=300&q=80',3),
  ('pm4','pizza-pizzas','pizzamonte','Hawaiana','Jamón y piña',6000,'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=300&q=80',4),
  ('pm5','pizza-pizzas','pizzamonte','Vegetariana','Vegetales frescos de la zona',6300,'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=300&q=80',5),
  ('pm6','pizza-pizzas','pizzamonte','Del Monte especial','La especial de la casa con todo',7500,'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=300&q=80',6),
  ('pm7','pizza-entradas','pizzamonte','Pan al ajo','Con mantequilla de ajo',2200,'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=300&q=80',1),
  ('pm8','pizza-entradas','pizzamonte','Palitos de mozzarella','Con salsa marinara',3200,'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=300&q=80',2),
  ('pm9','pizza-entradas','pizzamonte','Ensalada César','Con aderezo de la casa',3500,'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=300&q=80',3),
  ('pm10','pizza-bebidas','pizzamonte','Gaseosa','Lata 355ml',1200,'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=300&q=80',1),
  ('pm11','pizza-bebidas','pizzamonte','Limonada','Natural o con hierbabuena',1400,'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=300&q=80',2)
on conflict (id) do nothing;

-- Pollo Dota
insert into public.products (id,section_id,restaurant_id,name,description,price,image_url,sort_order) values
  ('pd1','pollo-pollo','pollodota','Cuarto de pollo frito','Con una guarnición',3200,'https://images.unsplash.com/photo-1626645738196-c2a7c87a8f58?w=300&q=80',1),
  ('pd2','pollo-pollo','pollodota','Medio pollo frito','Con dos guarniciones',5500,'https://images.unsplash.com/photo-1626645738196-c2a7c87a8f58?w=300&q=80',2),
  ('pd3','pollo-pollo','pollodota','Pollo entero','Para compartir',9800,'https://images.unsplash.com/photo-1626645738196-c2a7c87a8f58?w=300&q=80',3),
  ('pd4','pollo-pollo','pollodota','Alitas BBQ','Seis alitas en salsa BBQ',3800,'https://images.unsplash.com/photo-1626645738196-c2a7c87a8f58?w=300&q=80',4),
  ('pd5','pollo-pollo','pollodota','Dedos de pollo','Con papas fritas',3400,'https://images.unsplash.com/photo-1626645738196-c2a7c87a8f58?w=300&q=80',5),
  ('pd6','pollo-combos','pollodota','Combo personal','Cuarto de pollo, papas y bebida',4200,'https://images.unsplash.com/photo-1626645738196-c2a7c87a8f58?w=300&q=80',1),
  ('pd7','pollo-combos','pollodota','Combo familiar','Pollo entero, papas y ensalada',12500,'https://images.unsplash.com/photo-1626645738196-c2a7c87a8f58?w=300&q=80',2),
  ('pd8','pollo-acomp','pollodota','Papas fritas','Porción',1500,'https://images.unsplash.com/photo-1626645738196-c2a7c87a8f58?w=300&q=80',1),
  ('pd9','pollo-acomp','pollodota','Ensalada de repollo','Fresca',1200,'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=300&q=80',2),
  ('pd10','pollo-acomp','pollodota','Arroz','Porción',1000,'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?w=300&q=80',3),
  ('pd11','pollo-acomp','pollodota','Tajadas','Plátano maduro frito',1300,'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?w=300&q=80',4)
on conflict (id) do nothing;

-- Verde Cafetal
insert into public.products (id,section_id,restaurant_id,name,description,price,image_url,sort_order) values
  ('vc1','verde-bowls','verde','Bowl de quinoa','Quinoa, vegetales y aderezo de la casa',4200,'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=300&q=80',1),
  ('vc2','verde-bowls','verde','Buddha bowl','Granos, hojas verdes y semillas',4500,'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=300&q=80',2),
  ('vc3','verde-bowls','verde','Poke bowl','Atún, arroz y aguacate',5200,'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=300&q=80',3),
  ('vc4','verde-bowls','verde','Bowl de aguacate','Aguacate, huevo y quinoa',3900,'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=300&q=80',4),
  ('vc5','verde-ensaladas','verde','Ensalada verde','Hojas, pepino y aderezo ligero',3500,'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=300&q=80',1),
  ('vc6','verde-ensaladas','verde','Ensalada de pollo','Pollo a la plancha y vegetales',4200,'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=300&q=80',2),
  ('vc7','verde-ensaladas','verde','Caprese','Tomate, mozzarella y albahaca',3800,'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=300&q=80',3),
  ('vc8','verde-smoothies','verde','Smoothie verde','Espinaca, manzana y jengibre',2400,'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=300&q=80',1),
  ('vc9','verde-smoothies','verde','Smoothie de frutos rojos','Mora, fresa y banano',2500,'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=300&q=80',2),
  ('vc10','verde-smoothies','verde','Batido de proteína','Proteína, banano y avena',3000,'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=300&q=80',3),
  ('vc11','verde-wraps','verde','Wrap vegetariano','Vegetales y hummus',3600,'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=300&q=80',1),
  ('vc12','verde-wraps','verde','Wrap de pollo','Pollo, lechuga y aderezo',3900,'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=300&q=80',2)
on conflict (id) do nothing;

-- ===================== OPCIONES (variedad) ==============================
insert into public.product_options (id,product_id,name,multi,required,sort_order) values
  ('pm6-tamano','pm6','Tamaño',false,true,1),
  ('pd6-bebida','pd6','Bebida',false,true,1)
on conflict (id) do nothing;

insert into public.option_choices (id,option_id,label,price_delta,sort_order) values
  ('pm6-tamano-mediana','pm6-tamano','Mediana',0,1),
  ('pm6-tamano-grande','pm6-tamano','Grande',1500,2),
  ('pd6-bebida-gaseosa','pd6-bebida','Gaseosa',0,1),
  ('pd6-bebida-limonada','pd6-bebida','Limonada',0,2),
  ('pd6-bebida-fresco','pd6-bebida','Fresco natural',0,3)
on conflict (id) do nothing;
