import { describe, expect, it } from "vitest";
import nextConfig from "@/next.config";

describe("next.config", () => {
  it("keeps the image optimizer endpoint disabled", () => {
    expect(nextConfig.images?.unoptimized).toBe(true);
  });
});
