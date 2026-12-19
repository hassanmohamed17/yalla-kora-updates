#!/bin/bash
set -e
P=yallakora-app-ad9b4
APP=1:135795992139:android:89106297181edaaa430fce
T=$(gcloud auth print-access-token)
echo "=== google-services.json ==="
curl -s -H "Authorization: Bearer $T" "https://firebase.googleapis.com/v1beta1/projects/$P/androidApps/$APP/config" \
 | python3 -c "import json,sys,base64; print(base64.b64decode(json.load(sys.stdin)['configFileContents']).decode())"
echo "=== remote config before ==="
ET=$(curl -s -D /tmp/h.txt -H "Authorization: Bearer $T" -H "X-Goog-User-Project: $P" "https://firebaseremoteconfig.googleapis.com/v1/projects/$P/remoteConfig" | tee /tmp/rc.json | head -c 400)
grep -i '^etag:' /tmp/h.txt | head -1
echo "=== publishing ==="
E=$(grep -i '^etag:' /tmp/h.txt | head -1 | sed 's/^[Ee][Tt]ag: //' | tr -d '\r')
curl -s -X PUT \
 -H "Authorization: Bearer $T" -H "X-Goog-User-Project: $P" -H "Content-Type: application/json" -H "If-Match: $E" \
 -d '{"parameters":{
   "latest_version":{"defaultValue":{"value":"2.3"},"description":"Latest app version name shown to the user"},
   "latest_code":{"defaultValue":{"value":"14"},"description":"Latest versionCode. Newer than installed means an update is offered"},
   "min_supported_code":{"defaultValue":{"value":"1"},"description":"Lowest versionCode still allowed. Installed below this is a forced update"},
   "mandatory":{"defaultValue":{"value":"false"},"description":"true blocks the app until the user updates"},
   "download_url":{"defaultValue":{"value":"https://github.com/hassanmohamed17/yalla-kora-updates/releases/latest/download/yalla-kora-latest.apk"},"description":"Where the update button sends the user"},
   "page_url":{"defaultValue":{"value":"https://yallakora-app.blogspot.com/2026/12/yalla-kora-app-download.html"},"description":"Page the share button sends"}
 }}' "https://firebaseremoteconfig.googleapis.com/v1/projects/$P/remoteConfig" | head -c 900
echo
echo "DONE"
