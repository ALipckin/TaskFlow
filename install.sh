#!/bin/bash

docker network inspect task-network >/dev/null 2>&1 || docker network create task-network

git submodule sync
git submodule update --init --recursive
git config core.fileMode false

# Start TaskRestApiService first (contains Fluentd and Kafka)
(cd ./Backend/TaskRestApiService && cp .env.example .env && docker compose up -d --build)

echo "Waiting for Kafka to become healthy..."
until [ "$(docker inspect --format='{{.State.Health.Status}}' kafka 2>/dev/null)" == "healthy" ]; do
  sleep 1
done
echo "Kafka is started"

# Now start other services that depend on Fluentd
(cd ./Backend/AuthService && cp .env.example .env && docker  compose up -d --build) &
(cd ./Backend/TaskStorageService && cp .env.example .env && docker compose up -d --build) &
(cd ./Backend/NotifyService && cp .env.example .env && docker compose up -d --build) &
(cd ./Frontend && cp .env.example .env && docker compose up -d --build) &

wait