-- WARNING: This schema is for context only and is not meant to be run.
-- Table order and constraints may not be valid for execution.

CREATE TABLE public.profiles (
  user_id uuid NOT NULL,
  gender text,
  height numeric,
  weight numeric,
  waist numeric,
  bust numeric,
  shoulder numeric,
  hip numeric,
  body_shape text,
  photo_url text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT profiles_pkey PRIMARY KEY (user_id),
  CONSTRAINT profiles_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id)
);
CREATE TABLE public.wardrobe_items (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  image_url text NOT NULL,
  category text NOT NULL,
  description text DEFAULT ''::text,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT wardrobe_items_pkey PRIMARY KEY (id),
  CONSTRAINT wardrobe_items_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id)
);
CREATE TABLE public.planner_schedules (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  start_date date NOT NULL,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT planner_schedules_pkey PRIMARY KEY (id),
  CONSTRAINT planner_schedules_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id)
);
CREATE TABLE public.planner_schedule_days (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  schedule_id uuid NOT NULL,
  scheduled_date date NOT NULL,
  event text NOT NULL,
  outfit_image_path text,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT planner_schedule_days_pkey PRIMARY KEY (id),
  CONSTRAINT planner_schedule_days_schedule_id_fkey FOREIGN KEY (schedule_id) REFERENCES public.planner_schedules(id)
);
CREATE TABLE public.saved_looks (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  label text DEFAULT ''::text,
  source_type text NOT NULL CHECK (source_type = ANY (ARRAY['planner'::text, 'try_on'::text])),
  image_path text,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT saved_looks_pkey PRIMARY KEY (id),
  CONSTRAINT saved_looks_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id)
);
CREATE TABLE public.saved_look_items (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  saved_look_id uuid NOT NULL,
  wardrobe_item_id uuid NOT NULL,
  CONSTRAINT saved_look_items_pkey PRIMARY KEY (id),
  CONSTRAINT saved_look_items_saved_look_id_fkey FOREIGN KEY (saved_look_id) REFERENCES public.saved_looks(id),
  CONSTRAINT saved_look_items_wardrobe_item_id_fkey FOREIGN KEY (wardrobe_item_id) REFERENCES public.wardrobe_items(id)
);