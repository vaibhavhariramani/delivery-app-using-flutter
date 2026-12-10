# syntax=docker/dockerfile:1
#
# Self-contained demo of the rider app: the Flutter web build plus the Firebase
# Emulator Suite (Auth, Firestore, Hosting) seeded with a demo rider, shops and
# orders. Nothing in this image talks to a real Firebase project.
#
#   docker run --rm -p 8602:8602 -p 9099:9099 -p 8080:8080 -p 4000:4000 \
#     ghcr.io/vaibhavhariramani/delivery-app-using-flutter
#
# Then open http://localhost:8602 and sign in as rider@example.com / demo1234.

ARG FLUTTER_VERSION=3.50.2

# ---- 1. Build the Flutter web app in emulator mode -------------------------
# buildpack-deps already has git, curl, unzip and xz, which Flutter needs.
FROM buildpack-deps:trixie AS build
ARG FLUTTER_VERSION
RUN git clone --depth 1 --branch "${FLUTTER_VERSION}" https://github.com/flutter/flutter.git /opt/flutter
ENV PATH="/opt/flutter/bin:${PATH}"
RUN flutter config --no-analytics --enable-web && flutter precache --web

WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get
COPY . .
# The demo never uses real Firebase config; always build against the placeholder.
RUN cp tool/ci/firebase_options_stub.dart lib/firebase_options.dart \
 && flutter build web --release --no-web-resources-cdn \
      --dart-define=USE_FIREBASE_EMULATOR=true \
      --dart-define=FIREBASE_EMULATOR_HOST=localhost

# ---- 2. Emulators + seed + the built app ------------------------------------
# The Firestore emulator needs Java 21; the Firebase CLI needs Node.js.
FROM node:22-trixie-slim AS node
FROM eclipse-temurin:25-jre-noble
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
 && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx
RUN npm install -g firebase-tools@15 \
 && firebase setup:emulators:firestore \
 && firebase setup:emulators:ui

WORKDIR /demo
COPY tool/seed/package.json tool/seed/seed_emulator.mjs seed/
RUN cd seed && npm install --omit=dev --no-audit --no-fund
COPY docker/firebase.json docker/start.sh ./
COPY --from=build /app/build/web ./public

LABEL org.opencontainers.image.title="Local Bazaar rider app (demo)" \
      org.opencontainers.image.description="Flutter delivery partner app with a seeded Firebase emulator backend" \
      org.opencontainers.image.source="https://github.com/vaibhavhariramani/delivery-app-using-flutter" \
      org.opencontainers.image.licenses="MIT"

EXPOSE 8602 9099 8080 4000
CMD ["sh", "./start.sh"]
