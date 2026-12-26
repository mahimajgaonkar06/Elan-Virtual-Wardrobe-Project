
-- =====================================================
-- ELAN VIRTUAL WARDROBE
-- ADMIN DATABASE SETUP
-- =====================================================
-- Includes:
-- 1. Admin role and profile fields
-- 2. Feedbacks table
-- . Tickets table
-- 4. Admin verification function
-- 5. Row Level Security policies
-- 6. Supabase Realtime
--
-- IMPORTANT:
-- These queries document changes already applied
-- to the Supabase database on 20-12-2026.
-- Do not execute the entire file again blindly.
-- CREATE POLICY and ALTER PUBLICATION may fail
-- if their policies or tables are already present.
-- =====================================================


-- =====================================================
-- 1. PROFILE3S TABLE: ADMIN ROLE
-- =====================================================

ALTER TABLE public.profiles
ADD COLUMN IF NOT EXISTS role TEXT NOT NULL DEFAULT 'user'
CHECK (role IN ('user', 'admin'));


-- Assign admin role to the admin account

INSERT INTO public.profiles (user_id, role)
SELECT id, 'admin'
FROM auth.users
WHERE email = 'admin_elan01@gmail.com'
ON CONFLICT (user_id)
DO UPDATE SET role = 'admin';


-- =====================================================
-- 2. ADD ADMIN PROFILE INFORMATION
-- =====================================================

ALTER TABLE public.profiles
ADD COLUMN IF NOT EXISTS id UUID
GENERATED ALWAYS AS (user_id) STORED;

ALTER TABLE public.profiles
ADD COLUMN IF NOT EXISTS email TEXT,
ADD COLUMN IF NOT EXISTS full_name TEXT,
ADD COLUMN IF NOT EXISTS status TEXT DEFAULT 'active',
ADD COLUMN IF NOT EXISTS last_seen TIMESTAMPTZ;


CREATE UNIQUE INDEX IF NOT EXISTS profiles_id_unique
ON public.profiles (id);


-- Populate email and full name from Supabase Auth

UPDATE public.profiles AS p
SET
    email = u.email,
    full_name = COALESCE(
        u.raw_user_meta_data ->> 'full_name',
        u.raw_user_meta_data ->> 'name',
        p.full_name
    )
FROM auth.users AS u
WHERE p.user_id = u.id;


UPDATE public.profiles
SET status = 'active'
WHERE status IS NULL;


-- =====================================================
-- 3. FEEDBACKS TABLE
-- =====================================================

CREATE TABLE IF NOT EXISTS public.feedbacks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID
        REFERENCES auth.users(id)
        ON DELETE SET NULL,

    user_name TEXT,

    type TEXT NOT NULL
        CHECK (type IN ('review', 'complaint')),

    rating INTEGER
        CHECK (rating BETWEEN 1 AND 5),

    message TEXT NOT NULL,

    created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.feedbacks
ENABLE ROW LEVEL SECURITY;


-- =====================================================
-- 4. TICKETS TABLE
-- =====================================================

CREATE TABLE IF NOT EXISTS public.tickets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID
        REFERENCES auth.users(id)
        ON DELETE SET NULL,

    user_name TEXT,

    subject TEXT NOT NULL,

    message TEXT NOT NULL,

    priority TEXT NOT NULL DEFAULT 'medium'
        CHECK (priority IN ('low', 'medium', 'high')),

    status TEXT NOT NULL DEFAULT 'open'
        CHECK (status IN ('open', 'in progress', 'resolved')),

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.tickets
ENABLE ROW LEVEL SECURITY;


-- =====================================================
-- 5. ADMIN VERIFICATION FUNCTION
-- =====================================================

CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE user_id = (SELECT auth.uid())
          AND role = 'admin'
    );
$$;

GRANT EXECUTE ON FUNCTION public.is_admin()
TO authenticated;


-- =====================================================
-- 6. FEEDBACKS TABLE: RLS POLICIES
-- =====================================================

-- Users can submit their own feedback

CREATE POLICY "Users can submit own feedback"
ON public.feedbacks
FOR INSERT TO authenticated
WITH CHECK (auth.uid() = user_id);


-- Users can view their own feedback

CREATE POLICY "Users can view own feedback"
ON public.feedbacks
FOR SELECT TO authenticated
USING (auth.uid() = user_id);


-- Admins can view all feedback

CREATE POLICY "Admins can view all feedback"
ON public.feedbacks
FOR SELECT TO authenticated
USING (public.is_admin());


-- =====================================================
-- 7. TICKETS TABLE: RLS POLICIES
-- =====================================================

-- Users can submit their own support tickets

CREATE POLICY "Users can submit own tickets"
ON public.tickets
FOR INSERT TO authenticated
WITH CHECK (auth.uid() = user_id);


-- Users can view their own tickets

CREATE POLICY "Users can view own tickets"
ON public.tickets
FOR SELECT TO authenticated
USING (auth.uid() = user_id);


-- Admins can view all support tickets

CREATE POLICY "Admins can view all tickets"
ON public.tickets
FOR SELECT TO authenticated
USING (public.is_admin());


-- Admins can update ticket status

CREATE POLICY "Admins can update tickets"
ON public.tickets
FOR UPDATE TO authenticated
USING (public.is_admin())
WITH CHECK (public.is_admin());


-- =====================================================
-- 8. PROFILES TABLE: ADMIN ACCESS
-- =====================================================

-- Admins can view all user profiles

CREATE POLICY "Admins can view all profiles"
ON public.profiles
FOR SELECT TO authenticated
USING (public.is_admin());


-- =====================================================
-- 9. ENABLE SUPABASE REALTIME
-- =====================================================

ALTER PUBLICATION supabase_realtime
ADD TABLE
    public.profiles,
    public.feedbacks,
    public.tickets;

-- =====================================================
-- 10. PROTECT ADMIN ROLE
-- =====================================================

CREATE OR REPLACE FUNCTION public.protect_profile_role()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF auth.uid() IS NOT NULL
       AND NOT public.is_admin()
       AND NEW.role IS DISTINCT FROM 'user' THEN

        RAISE EXCEPTION 'You are not allowed to assign an admin role.';
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS protect_profile_role_trigger
ON public.profiles;

CREATE TRIGGER protect_profile_role_trigger
BEFORE INSERT OR UPDATE OF role
ON public.profiles
FOR EACH ROW
EXECUTE FUNCTION public.protect_profile_role();