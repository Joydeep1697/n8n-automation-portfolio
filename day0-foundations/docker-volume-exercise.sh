#!/usr/bin/env bash
# Proves that container data survives deletion only when a volume is mounted.
set -u

test_case() {
  label="$1"; shift
  echo; echo "=== $label ==="
  docker rm -f pg-test >/dev/null 2>&1
  docker run -d --name pg-test -e POSTGRES_PASSWORD=test "$@" postgres:16-alpine >/dev/null
  sleep 6
  docker exec pg-test psql -U postgres -c "CREATE TABLE leads(name text); INSERT INTO leads VALUES ('Priya');" >/dev/null

  echo "Deleting the container..."
  docker rm -f pg-test >/dev/null
  docker run -d --name pg-test -e POSTGRES_PASSWORD=test "$@" postgres:16-alpine >/dev/null
  sleep 6

  if docker exec pg-test psql -U postgres -tAc "SELECT name FROM leads;" 2>/dev/null | grep -q Priya; then
    echo "Survived: data is still there"
  else
    echo "Gone: the table disappeared with the container"
  fi
  docker rm -f pg-test >/dev/null
}

test_case "Without a volume"
test_case "With a named volume" -v pg-test-data:/var/lib/postgresql/data
docker volume rm pg-test-data >/dev/null
echo; echo "Cleaned up. Lesson: n8n and Postgres must always have volumes."
