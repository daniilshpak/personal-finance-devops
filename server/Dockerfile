# Build stage
FROM node:25-alpine AS builder

WORKDIR /app/

COPY package*.json /app/
RUN npm ci

COPY . /app/

RUN npx prisma generate


# Migration stage
FROM node:25-alpine AS migration

WORKDIR /app/

COPY migration/package*.json ./
RUN npm ci --omit=dev && npm cache clean --force

COPY prisma/schema.prisma ./prisma/
COPY prisma/migrations/ ./prisma/migrations/

# Apply available OS security patches and remove unused npm tooling.
RUN apk upgrade --no-cache && \
    rm -rf /usr/local/lib/node_modules/npm \
           /usr/local/bin/npm \
           /usr/local/bin/npx

USER node

CMD ["node", "node_modules/prisma/build/index.js", "migrate", "deploy"]


# Production dependencies stage
FROM builder AS production-deps

RUN npm prune --omit=dev


# Runtime stage
FROM node:25-alpine AS runtime

# Apply available OS security patches and remove unused npm tooling.
RUN apk upgrade --no-cache && \
    rm -rf /usr/local/lib/node_modules/npm \
           /usr/local/bin/npm \
           /usr/local/bin/npx

WORKDIR /app/

COPY --from=production-deps /app/node_modules/ /app/node_modules/
COPY --from=production-deps /app/package.json /app/
COPY --from=production-deps /app/src/ /app/src/
COPY --from=production-deps /app/prisma/ /app/prisma/

EXPOSE 4000

ENV NODE_ENV=production

USER node

CMD ["node", "src/index.js"]