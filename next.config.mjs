/** @type {import('next').NextConfig} */
const nextConfig = {
  basePath: process.env.NEXT_PUBLIC_BASE_PATH || '/rm',
  // A self-contained server for the Docker image (Dockerfile sets NEXT_OUTPUT=standalone). Left off
  // for `next dev` / `next start` so local runs are unchanged.
  ...(process.env.NEXT_OUTPUT === 'standalone' ? { output: 'standalone' } : {}),
};

export default nextConfig;
