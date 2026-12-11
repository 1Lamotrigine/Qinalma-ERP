#!/bin/sh
# Run from the application directory with the Compose database running.
set -eu
umask 077
archive=${1:?Укажите путь для нового файла резервной копии}
if [ -e "$archive" ]; then
  echo "Файл уже существует" >&2
  exit 1
fi
temporary=$(mktemp "${archive}.XXXXXX")
trap 'rm -f "$temporary"' EXIT
docker compose exec -T db sh -ec 'pg_dump -Fc -U "$POSTGRES_USER" "$POSTGRES_DB"' > "$temporary"
docker compose exec -T db sh -ec '
  check_db="pulse_restore_$(date +%s)_$$"
  createdb -U "$POSTGRES_USER" -T template0 "$check_db"
  cleanup() { dropdb -U "$POSTGRES_USER" "$check_db"; }
  trap cleanup EXIT
  pg_restore --exit-on-error --single-transaction -U "$POSTGRES_USER" -d "$check_db"
  psql -X -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$check_db" -c "SELECT count(*) AS applied_migrations FROM schema_migrations"
' < "$temporary"
ln "$temporary" "$archive"
