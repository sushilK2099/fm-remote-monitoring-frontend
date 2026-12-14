# syntax=docker/dockerfile:1.7
# Image for this frontend. The only build-time value is the base path; every API address is relative,
# so one image serves every org.
#   docker build --secret id=npmrc,src=$HOME/.npmrc --build-arg BASE_PATH=/rm -t <image>:<tag> .

FROM node:24-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
# postinstall (fm-themes-sync) runs here and copies the theme CSS into public/themes.
RUN --mount=type=secret,id=npmrc,target=/root/.npmrc npm ci
COPY . .
# This app has no public/ (no theme sync); the runtime stage copies one, so make sure it exists.
RUN mkdir -p public
ARG BASE_PATH=/rm
ENV NEXT_PUBLIC_BASE_PATH=$BASE_PATH NEXT_OUTPUT=standalone NEXT_TELEMETRY_DISABLED=1
# `next build` directly: the npm prebuild hook guards a LOCAL dev server and has no meaning here.
RUN npx next build

FROM node:24-slim
ENV NODE_ENV=production PORT=3000 HOSTNAME=0.0.0.0 NEXT_TELEMETRY_DISABLED=1
WORKDIR /app
COPY --from=build --chown=node:node /app/.next/standalone ./
COPY --from=build --chown=node:node /app/.next/static ./.next/static
COPY --from=build --chown=node:node /app/public ./public
USER node
EXPOSE 3000
CMD ["node", "server.js"]
