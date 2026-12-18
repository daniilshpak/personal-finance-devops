# Build stage
FROM node:22-alpine AS builder

WORKDIR /app/

COPY package*.json /app/
RUN npm ci

COPY . /app/

ARG VITE_API_URL=/api
ENV VITE_API_URL=${VITE_API_URL}

RUN npm run build


# Runtime stage
FROM nginx:stable-alpine AS runtime

# Apply available OS security patches, including BusyBox updates.
RUN apk upgrade --no-cache

COPY --from=builder /app/dist/ /usr/share/nginx/html/
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80