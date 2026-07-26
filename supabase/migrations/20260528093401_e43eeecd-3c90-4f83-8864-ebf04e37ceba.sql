
-- Sequence starting at 100001 for human-friendly numeric codes
CREATE SEQUENCE IF NOT EXISTS public.user_code_seq START 100001;

ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS user_code TEXT UNIQUE;

-- Backfill existing profiles
UPDATE public.profiles
SET user_code = nextval('public.user_code_seq')::text
WHERE user_code IS NULL;

-- Default for new rows
ALTER TABLE public.profiles
  ALTER COLUMN user_code SET DEFAULT nextval('public.user_code_seq')::text;

ALTER TABLE public.profiles
  ALTER COLUMN user_code SET NOT NULL;

-- Update handle_new_user to ensure user_code is set on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
BEGIN
  INSERT INTO public.profiles (user_id, phone, user_code)
    VALUES (NEW.id, NEW.phone, nextval('public.user_code_seq')::text)
    ON CONFLICT (user_id) DO NOTHING;
  INSERT INTO public.subscriptions (user_id) VALUES (NEW.id) ON CONFLICT (user_id) DO NOTHING;
  RETURN NEW;
END;
$function$;
