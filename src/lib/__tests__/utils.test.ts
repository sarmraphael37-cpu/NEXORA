import { describe, expect, it } from "vitest";
import { cn } from "@/lib/utils";

describe("cn", () => {
  it("joins class names", () => {
    expect(cn("foo", "bar")).toBe("foo bar");
  });

  it("merges conflicting tailwind classes with the last one winning", () => {
    expect(cn("px-2 px-4")).toBe("px-4");
  });

  it("handles conditional and falsy values", () => {
    expect(cn("base", false && "hidden", null, undefined, "active")).toBe(
      "base active"
    );
  });
});
