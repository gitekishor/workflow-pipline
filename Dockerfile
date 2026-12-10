FROM php:8.3-cli-alpine
ARG APP_ENV=dev
ENV APP_ENV=${APP_ENV}
WORKDIR /app
COPY app/ /app/app/
EXPOSE 8080
CMD ["php", "-S", "0.0.0.0:8080", "-t", "app"]