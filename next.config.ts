import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // The app renders no next/image. Turning the optimizer off makes /_next/image return 404, so the
  // image-optimization code path (the source of several critical Next advisories) is unreachable.
  images: { unoptimized: true },
};

export default nextConfig;
