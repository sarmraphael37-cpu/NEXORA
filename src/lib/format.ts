import { siteConfig } from "@/config/site";

/**
 * Formatting helpers. Centralized so currency/locale changes are a
 * single-point configuration.
 */

const currencyFormatter = new Intl.NumberFormat(siteConfig.currencyLocale, {
  style: "currency",
  currency: siteConfig.currency,
  minimumFractionDigits: 0,
  maximumFractionDigits: 0,
});

const decimalCurrencyFormatter = new Intl.NumberFormat(
  siteConfig.currencyLocale,
  {
    style: "currency",
    currency: siteConfig.currency,
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  }
);

const compactNumberFormatter = new Intl.NumberFormat(siteConfig.currencyLocale, {
  notation: "compact",
  maximumFractionDigits: 1,
});

const integerFormatter = new Intl.NumberFormat(siteConfig.currencyLocale, {
  maximumFractionDigits: 0,
});

/** Format an amount in the marketplace currency (integer units). */
export function formatCurrency(value: number): string {
  if (Number.isInteger(value)) {
    return currencyFormatter.format(value);
  }
  return decimalCurrencyFormatter.format(value);
}

/** Format an amount with exactly two decimals (useful for totals/taxes). */
export function formatCurrencyPrecise(value: number): string {
  return decimalCurrencyFormatter.format(value);
}

/** Compact number, e.g. 12.4K for analytics widgets. */
export function formatCompactNumber(value: number): string {
  return compactNumberFormatter.format(value);
}

/** Plain integer grouping, e.g. 1,250. */
export function formatNumber(value: number): string {
  return integerFormatter.format(value);
}

/** Percentage without rounding surprises. */
export function formatPercent(value: number, digits = 1): string {
  return `${value.toFixed(digits)}%`;
}

export type DateStyle =
  | "short"
  | "medium"
  | "long"
  | "dateTime"
  | "dateTimeShort";

const dateFormatters: Record<DateStyle, Intl.DateTimeFormat> = {
  short: new Intl.DateTimeFormat(siteConfig.currencyLocale, {
    dateStyle: "medium",
  }),
  medium: new Intl.DateTimeFormat(siteConfig.currencyLocale, {
    dateStyle: "long",
  }),
  long: new Intl.DateTimeFormat(siteConfig.currencyLocale, {
    dateStyle: "full",
  }),
  dateTime: new Intl.DateTimeFormat(siteConfig.currencyLocale, {
    dateStyle: "medium",
    timeStyle: "short",
  }),
  dateTimeShort: new Intl.DateTimeFormat(siteConfig.currencyLocale, {
    dateStyle: "short",
    timeStyle: "short",
  }),
};

export function formatDate(
  date: Date | string | number,
  style: DateStyle = "dateTime"
): string {
  const parsed = typeof date === "string" || typeof date === "number" ? new Date(date) : date;
  if (Number.isNaN(parsed.getTime())) {
    return "—";
  }
  return dateFormatters[style].format(parsed);
}

/** Percentage discount between a compare-at price and a sale price. */
export function calculateDiscountPercent(
  price: number,
  compareAtPrice: number | null | undefined
): number {
  if (!compareAtPrice || compareAtPrice <= 0 || price >= compareAtPrice) {
    return 0;
  }
  return Math.round((1 - price / compareAtPrice) * 100);
}

/** Time-ago style relative label, e.g. "3 days ago". */
export function formatRelativeTime(date: Date | string | number): string {
  const parsed = typeof date === "string" || typeof date === "number" ? new Date(date) : date;
  if (Number.isNaN(parsed.getTime())) {
    return "—";
  }
  const now = Date.now();
  const delta = now - parsed.getTime();
  const seconds = Math.floor(delta / 1000);
  const minutes = Math.floor(seconds / 60);
  const hours = Math.floor(minutes / 60);
  const days = Math.floor(hours / 24);
  const months = Math.floor(days / 30);
  const years = Math.floor(days / 365);

  if (seconds < 60) return "just now";
  if (minutes < 60) return `${minutes} minute${minutes === 1 ? "" : "s"} ago`;
  if (hours < 24) return `${hours} hour${hours === 1 ? "" : "s"} ago`;
  if (days < 30) return `${days} day${days === 1 ? "" : "s"} ago`;
  if (months < 12) return `${months} month${months === 1 ? "" : "s"} ago`;
  return `${years} year${years === 1 ? "" : "s"} ago`;
}

/** Slugify a string for SEO-friendly URLs. */
export function slugify(value: string): string {
  return value
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9\s-]/g, "")
    .replace(/[\s_]+/g, "-")
    .replace(/-+/g, "-")
    .replace(/^-|-$/g, "");
}

/** Mask an identifier for display/logs, e.g. ord_ab1234 -> ord_ab1****. */
export function maskId(value: string, visible = 4): string {
  if (value.length <= visible) return "****";
  return `${value.slice(0, visible)}${"*".repeat(Math.min(value.length - visible, 6))}`;
}
