#!/bin/bash
set -e
P=yallakora-app-ad9b4
T=$(gcloud auth print-access-token)
CODE=$(curl -s -o /tmp/rc.json -D /tmp/h.txt -w '%{http_code}' -H "Authorization: Bearer $T" -H "X-Goog-User-Project: $P" "https://firebaseremoteconfig.googleapis.com/v1/projects/$P/remoteConfig")
echo "GET status $CODE"
E=$(grep -i '^etag:' /tmp/h.txt | head -1 | cut -d' ' -f2- | tr -d '\r')
echo "etag [${E}]"
[ -z "$E" ] && E='*'
OUT=$(curl -s -w '\nHTTP %{http_code}\n' -X PUT \
 -H "Authorization: Bearer $T" -H "X-Goog-User-Project: $P" -H "Content-Type: application/json" -H "If-Match: $E" \
 -d '{"parameters":{
   "latest_version":{"defaultValue":{"value":"2.3"},"description":"Latest app version name shown to the user"},
   "latest_code":{"defaultValue":{"value":"14"},"description":"Latest versionCode; newer than installed means an update is offered"},
   "min_supported_code":{"defaultValue":{"value":"1"},"description":"Lowest versionCode still allowed; installed below this forces an update"},
   "mandatory":{"defaultValue":{"value":"false"},"description":"true blocks the app until the user updates"},
   "download_url":{"defaultValue":{"value":"https://github.com/hassanmohamed17/yalla-kora-updates/releases/latest/download/yalla-kora-latest.apk"},"description":"Where the update button sends the user"},
   "page_url":{"defaultValue":{"value":"https://yallakora-app.blogspot.com/2026/12/yalla-kora-app-download.html"},"description":"Page the share button sends"}
 }}' "https://firebaseremoteconfig.googleapis.com/v1/projects/$P/remoteConfig")
echo "$OUT" | tail -3
echo "=== verify ==="
curl -s -H "Authorization: Bearer $T" -H "X-Goog-User-Project: $P" "https://firebaseremoteconfig.googleapis.com/v1/projects/$P/remoteConfig" | python3 -c "import json,sys; d=json.load(sys.stdin); print({k:v['defaultValue']['value'] for k,v in d.get('parameters',{}).items()})"
echo DONE2
