DO $$ BEGIN
 IF current_database()<>'practice' OR current_user<>'student' THEN RAISE EXCEPTION 'Только учебная БД'; END IF;
END $$;
TRUNCATE public.users,public.products,public.orders,public.order_items,public.payments RESTART IDENTITY;
