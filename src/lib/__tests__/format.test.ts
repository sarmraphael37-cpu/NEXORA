import { describe, expect, it } from "vitest";
import {
  calculateDiscountPercent,
  formatCurrency,
  formatNumber,
  slugify,
} from "@/lib/format";

describe("calculateDiscountPercent", () => {
  it("returns 0 when no compare-at price", () => {
    expect(calculateDiscountPercent(100, null)).toBe(0);
    expect(calculateDiscountPercent(100, undefined)).toBe(0);
  });

  it("returns 0 when compare-at is not higher", () => {
    expect(calculateDiscountPercent(100, 100)).toBe(0);
    expect(calculateDiscountPercent(100, 50)).toBe(0);
  });

  it("computes the percentage discount", () => {
    expect(calculateDiscountPercent(75, 100)).toBe(25);
    expect(calculateDiscountPercent(50, 200)).toBe(75);
  });

  it("rounds to nearest integer", () => {
    expect(calculateDiscountPercent(33, 100)).toBe(67);
  });
});

describe("formatCurrency", () => {
  it("formats integer amounts without decimals", () => {
    expect(formatCurrency(25000)).toBe("FCFA 25,000");
  });

  it("formats fractional amounts with two decimals", () => {
    expect(formatCurrency(25000.5)).toContain("50");
  });
});

describe("formatNumber", () => {
  it("groups thousands", () => {
    expect(formatNumber(1234567)).toBe("1,234,567");
  });
});

describe("slugify", () => {
  it("lowercases and replaces spaces", () => {
    expect(slugify("Gaming Laptop")).toBe("gaming-laptop");
  });

  it("strips special characters", () => {
    expect(slugify("Café N°1!")).toBe("caf-n1");
  });

  it("collapses multiple separators", () => {
    expect(slugify("a  --  b")).toBe("a-b");
  });

  it("handles accents removal fallback", () => {
    expect(slugify("Hello, World")).toBe("hello-world");
  });
});
