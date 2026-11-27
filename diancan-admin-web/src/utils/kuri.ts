export interface FlavorSnapshot {
  sauce?: string;
  spice?: string;
  options?: string[];
  note?: string;
}

export function flavorText(flavor?: FlavorSnapshot | null) {
  return flavor ? [flavor.sauce, flavor.spice, ...(flavor.options || []), flavor.note].filter(Boolean).join(' · ') : '';
}

export function menuImage(url?: string | null) {
  if (!url?.startsWith('/kuri/')) return url || '';
  return new URL(url, new URL(import.meta.env.VITE_SERVICE_BASE_URL || '/', window.location.origin)).href;
}
