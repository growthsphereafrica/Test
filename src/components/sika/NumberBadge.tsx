import React from "react";

export function NumberBadge({
  n,
  highlight = false,
  size = "md",
}: {
  n: string | number;
  highlight?: boolean;
  size?: "sm" | "md" | "lg";
}) {
  const sizeClasses = {
    sm: "h-6 w-6 text-xs",
    md: "h-8 w-8 text-sm",
    lg: "h-10 w-10 text-lg",
  };

  return (
    <span
      className={
        "inline-grid shrink-0 place-items-center rounded-full font-black " +
        sizeClasses[size] + " " +
        (highlight
          ? "bg-primary text-primary-foreground"
          : "border border-border bg-muted text-foreground")
      }
      aria-hidden
    >
      {n}
    </span>
  );
}
