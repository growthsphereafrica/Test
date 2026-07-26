
-- Add referral_code to profiles so we can look up referrers
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS referral_code TEXT;

-- Create index for fast lookup
CREATE INDEX IF NOT EXISTS idx_profiles_referral_code ON public.profiles (referral_code);

-- Update referrals table to allow nullable referrer (will be resolved on lookup)
ALTER TABLE public.referrals ALTER COLUMN referrer_user_id DROP NOT NULL;
