# Развёртывание Qinalma ERP

Запускайте команды из каталога приложения. Выпуск тега вида v1.0.0 запускает сборку образа в GitHub Container Registry. На сервере задайте PULSE_IMAGE с digest опубликованного образа, PHX_HOST с публичным DNS-именем и отдельные секреты в .env по образцу .env.example. Используйте отдельную базу и пароль администратора для продакшена. Сохраните CLOAK_KEY в защищённом хранилище для восстановления кадровых данных.

Направьте DNS на сервер и откройте TCP 80 и 443. Caddy получает сертификат для PHX_HOST. PostgreSQL и Phoenix доступны через внутреннюю сеть Compose.

```sh
export COMPOSE_FILE=docker-compose.yml:deploy/compose.prod.yml
docker compose config -q
docker compose pull
docker compose up -d --no-build
docker compose ps
curl --fail --head "https://$PHX_HOST/sign-in"
docker compose logs --since=10m proxy web db
```

Перед обновлением выполните проверку восстановления. Скрипт создаёт архив с закрытыми правами, восстанавливает его в отдельной базе, проверяет таблицу миграций и удаляет временную базу. Готовый архив перенесите в защищённое хранилище.

```sh
./deploy/verify-backup.sh "pulse-$(date +%F-%H%M%S).dump"
```

Для аварийного восстановления подготовьте отдельный экземпляр PostgreSQL с пустой базой, восстановите архив командой pg_restore --exit-on-error --single-transaction -d DATABASE ARCHIVE, подключите исходный CLOAK_KEY и версию приложения на момент копирования. До переключения трафика проверьте вход, расшифровку кадровой карточки и оборотно-сальдовую ведомость. Для диагностики медленных запросов используйте журнал контейнера db.
