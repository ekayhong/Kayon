# Stage 1 — Build Flutter web
FROM ghcr.io/cirruslabs/flutter:stable AS builder

WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .
ARG API_BASE_URL=http://10.0.0.222:8080/api
ARG BILLING_BASE_URL=http://10.0.0.222:8081
ARG DOCUMENTS_BASE_URL=http://10.0.0.222:8083/api
ARG SOCIAL_BASE_URL=http://10.0.0.222:8084/api
ARG NOTIFICATIONS_HUB_URL=http://10.0.0.222:8080/hubs/notifications

RUN flutter build web --release \
    --dart-define=API_BASE_URL=$API_BASE_URL \
    --dart-define=BILLING_BASE_URL=$BILLING_BASE_URL \
    --dart-define=DOCUMENTS_BASE_URL=$DOCUMENTS_BASE_URL \
    --dart-define=SOCIAL_BASE_URL=$SOCIAL_BASE_URL \
    --dart-define=NOTIFICATIONS_HUB_URL=$NOTIFICATIONS_HUB_URL

# Stage 2 — Serve with nginx
FROM nginx:alpine

COPY --from=builder /app/build/web /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
