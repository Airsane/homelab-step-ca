#!/usr/bin/env bash

set -e

NAME=$1
DOMAIN="home.arpa"
VALIDITY="8760h"

if [ -z "$NAME" ]; then
  echo "Usage: ./generate.sh truenas"
  exit 1
fi

FQDN="$NAME.$DOMAIN"

echo "Generating cert for $FQDN..."

MSYS_NO_PATHCONV=1 docker exec -it \
-e STEP_PROVISIONER_PASSWORD="supersecretpassword" \
step-ca \
step ca certificate \
--ca-url https://localhost:9000 \
"$FQDN" \
"/home/step/certs/$NAME.crt" \
"/home/step/certs/$NAME.key" \
--san "$FQDN" \
--not-after "$VALIDITY"

mkdir -p certs/$NAME

docker cp step-ca:/home/step/certs/$NAME.crt certs/$NAME/cert.crt
docker cp step-ca:/home/step/certs/$NAME.key certs/$NAME/cert.key
docker cp step-ca:/home/step/certs/intermediate_ca.crt certs/$NAME/intermediate.crt

cat certs/$NAME/cert.crt certs/$NAME/intermediate.crt > certs/$NAME/fullchain.crt

rm certs/$NAME/intermediate.crt

echo "✅ DONE -> certs/$NAME"
