#!/bin/bash
set -e
P=yallakora-app-ad9b4
T=$(gcloud auth print-access-token)
curl -s -o /dev/null -D /tmp/h.txt -H "Authorization: Bearer $T" -H "X-Goog-User-Project: $P" "https://firebaseremoteconfig.googleapis.com/v1/projects/$P/remoteConfig"
E=$(grep -i '^etag:' /tmp/h.txt | head -1 | cut -d' ' -f2- | tr -d '\r')
[ -z "$E" ] && E='*'
echo "etag [$E]"
curl -s -w '\nHTTP %{http_code}\n' -X PUT \
 -H "Authorization: Bearer $T" -H "X-Goog-User-Project: $P" -H "Content-Type: application/json" -H "If-Match: $E" \
 -d '{"parameters":{
   "latest_version":{"defaultValue":{"value":"2.7"},"description":"Latest app version name shown to the user"},
   "latest_code":{"defaultValue":{"value":"18"},"description":"Latest versionCode. Newer than installed means an update is offered"},
   "min_supported_code":{"defaultValue":{"value":"0"},"description":"Lowest versionCode still allowed; keep 0 so a phone that cannot read its own version is never blocked"},
   "mandatory":{"defaultValue":{"value":"false"},"description":"true blocks the app until the user updates"},
   "download_url":{"defaultValue":{"value":"https://github.com/hassanmohamed17/yalla-kora-updates/releases/latest/download/yalla-kora-latest.apk"},"description":"Where the update button sends the user"},
   "page_url":{"defaultValue":{"value":"https://yallakora-app.blogspot.com/2026/12/yalla-kora-app-download.html"},"description":"Page the share button sends"}
 }}' "https://firebaseremoteconfig.googleapis.com/v1/projects/$P/remoteConfig" | tail -2
echo "=== read back ==="
curl -s -H "Authorization: Bearer $T" -H "X-Goog-User-Project: $P" "https://firebaseremoteconfig.googleapis.com/v1/projects/$P/remoteConfig" | python3 -c "import json,sys; d=json.load(sys.stdin); print({k:v['defaultValue']['value'] for k,v in d.get('parameters',{}).items()})"
echo RCPUBLISHED
