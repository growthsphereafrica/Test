export function formatGhs(amount: number) {
  try {
    return new Intl.NumberFormat("en-GH", {
      style: "currency",
      currency: "GHS",
      maximumFractionDigits: 2,
    }).format(amount);
  } catch {
    return `₵${amount.toFixed(2)}`;
  }
}

export function formatTime(iso: string) {
  const d = new Date(iso);
  return d.toLocaleString("en-GH", {
    weekday: "short",
    month: "short",
    day: "numeric",
    hour: "2-digit",
    minute: "2-digit",
  });
}
