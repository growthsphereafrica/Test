
-- Replace the overly permissive INSERT policy with one restricted to service role
DROP POLICY IF EXISTS "Service role can insert notifications" ON public.notifications;

-- Create a security definer function for system notification insertion
CREATE OR REPLACE FUNCTION public.insert_notification(
  p_user_id UUID,
  p_title TEXT,
  p_body TEXT,
  p_type TEXT DEFAULT 'info'
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
BEGIN
  INSERT INTO public.notifications (user_id, title, body, type)
  VALUES (p_user_id, p_title, p_body, p_type);
END;
$$;
