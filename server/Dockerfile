# Build stage
FROM node:22-alpine AS builder

WORKDIR /app/

COPY package*.json /app/
RUN npm ci

COPY . /app/

RUN npx prisma generate


# Migration stage
FROM builder AS migration

CMD ["npx", "prisma", "migrate", "deploy"]


# Production dependencies
FROM builder AS production-deps

RUN npm prune --omit=dev


# Runtime stage
FROM node:22-alpine AS runtime

WORKDIR /app/

COPY --from=production-deps /app/node_modules/ /app/node_modules/
COPY --from=production-deps /app/package.json /app/
COPY --from=production-deps /app/src/ /app/src/
COPY --from=production-deps /app/prisma/ /app/prisma/

EXPOSE 4000

ENV NODE_ENV=production

USER node

CMD ["npm", "start"]