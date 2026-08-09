import Link from "next/link";
import { cn } from "@/lib/utils";

interface LogoProps {
  className?: string;
  href?: string;
  showWordmark?: boolean;
}

export function Logo({
  className,
  href = "/",
  showWordmark = true,
}: LogoProps) {
  const mark = (
    <span
      aria-hidden="true"
      className="grid size-8 shrink-0 place-items-center rounded-lg bg-primary text-primary-foreground"
    >
      <svg
        viewBox="0 0 24 24"
        fill="none"
        className="size-5"
        aria-label="NEXORA"
      >
        <path
          d="M4 18V7.5L14.5 17.5C14.5 12 16 9 20 6.5"
          stroke="currentColor"
          strokeWidth="2.4"
          strokeLinecap="round"
          strokeLinejoin="round"
        />
        <path
          d="M4 18H20"
          stroke="currentColor"
          strokeWidth="2.4"
          strokeLinecap="round"
        />
      </svg>
    </span>
  );

  const wordmark = showWordmark && (
    <span className="font-heading text-lg font-semibold tracking-[0.18em] text-foreground">
      NEXORA
    </span>
  );

  return (
    <Link
      href={href}
      className={cn(
        "inline-flex items-center gap-2.5 rounded-md focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring",
        className
      )}
    >
      {mark}
      {wordmark}
    </Link>
  );
}
