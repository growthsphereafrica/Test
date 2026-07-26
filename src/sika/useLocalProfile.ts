import { z } from "zod";

const LS_KEY = "sika_kasa_profile_v1";

export const localProfileSchema = z.object({
  phone: z
    .string()
    .trim()
    .min(7, "Phone too short")
    .max(20, "Phone too long")
    .regex(/^[+0-9\s-]+$/, "Invalid phone"),
  momo: z
    .string()
    .trim()
    .min(7, "MoMo too short")
    .max(20, "MoMo too long")
    .regex(/^[+0-9\s-]+$/, "Invalid MoMo"),
});

export type LocalProfile = z.infer<typeof localProfileSchema>;

export function loadLocalProfile(): LocalProfile | null {
  try {
    const raw = localStorage.getItem(LS_KEY);
    if (!raw) return null;
    const json = JSON.parse(raw);
    const parsed = localProfileSchema.safeParse(json);
    return parsed.success ? parsed.data : null;
  } catch {
    return null;
  }
}

export function saveLocalProfile(profile: LocalProfile) {
  localStorage.setItem(LS_KEY, JSON.stringify(profile));
}

export function clearLocalProfile() {
  localStorage.removeItem(LS_KEY);
}

export function hasLocalProfile() {
  return Boolean(loadLocalProfile());
}
