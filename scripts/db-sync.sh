#!/bin/bash
set -a
source .env
set +a

mysqldump -h 127.0.0.1 -P 3308 -u $MYSQL_USER -p$MYSQL_PASSWORD --set-gtid-purged=OFF quizgame > /tmp/prod-dump.sql
mysql -h 127.0.0.1 -P 3307 -u $MYSQL_USER -p$MYSQL_PASSWORD quizgame < /tmp/prod-dump.sql