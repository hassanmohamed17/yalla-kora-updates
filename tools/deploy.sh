#!/bin/bash
set -e
S=yallakora-app-ad9b4
T=$(gcloud auth print-access-token)
W=$(mktemp -d); cd "$W"
curl -sL https://yallakora-app-ad9b4.web.app/ -o index.html
curl -sL https://raw.githubusercontent.com/hassanmohamed17/yalla-kora-updates/main/latest.json -o latest.json
gzip -c index.html > index.html.gz
gzip -c latest.json > latest.json.gz
H1=$(sha256sum index.html.gz | cut -d' ' -f1)
H2=$(sha256sum latest.json.gz | cut -d' ' -f1)
V=$(curl -s -X POST -H "Authorization: Bearer $T" -H 'Content-Type: application/json' -d '{"config":{}}' "https://firebasehosting.googleapis.com/v1beta1/sites/$S/versions" | python3 -c 'import json,sys;print(json.load(sys.stdin)["name"])')
U=$(curl -s -X POST -H "Authorization: Bearer $T" -H 'Content-Type: application/json' -d "{\"files\":{\"/index.html\":\"$H1\",\"/latest.json\":\"$H2\"}}" "https://firebasehosting.googleapis.com/v1beta1/$V:populateFiles" | python3 -c 'import json,sys;print(json.load(sys.stdin)["uploadUrl"])')
curl -s -X POST -H "Authorization: Bearer $T" -H 'Content-Type: application/octet-stream' --data-binary @index.html.gz "$U/$H1"
curl -s -X POST -H "Authorization: Bearer $T" -H 'Content-Type: application/octet-stream' --data-binary @latest.json.gz "$U/$H2"
curl -s -X PATCH -H "Authorization: Bearer $T" -H 'Content-Type: application/json' -d '{"status":"FINALIZED"}' "https://firebasehosting.googleapis.com/v1beta1/$V?updateMask=status"
curl -s -X POST -H "Authorization: Bearer $T" -H 'Content-Type: application/json' -d '{}' "https://firebasehosting.googleapis.com/v1beta1/sites/$S/releases?versionName=$V"
echo DEPLOYED
