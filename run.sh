#!/usr/bin/env bash
set -e

docker rm -f kachan-01-web kachan-01-db 2>/dev/null || true

docker build --build-arg VERSION=2.0 -t kachan-01/probe:2.0 .

docker volume create kachan-01-data

docker run -d --name kachan-01-db \
  -e POSTGRES_PASSWORD=lab -e POSTGRES_DB=lab \
  -v kachan-01-data:/var/lib/postgresql/data \
  -p 8005:5432 postgres:16-alpine

docker run -d --name kachan-01-web \
  --add-host host.docker.internal:host-gateway \
  -e DATABASE_URL=postgresql://postgres:lab@host.docker.internal:8005/lab \
  -p 8003:5001 kachan-01/probe:2.0

SECONDS=0
until curl -sf -m 3 localhost:8003/notes > /dev/null || [ $SECONDS -ge 60 ]; do sleep 2; done
curl -s localhost:8003/notes | python3 -m json.tool --no-ensure-ascii
echo
