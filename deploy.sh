#!/bin/bash
set -euo pipefail

SRODOWISKO="${1:-staging}"
DATA=$(date +"%Y-%m-%d_%H-%M-%S")
LOG_FILE="logs/deploy_${DATA}.log"
WERSJA=$(cat config/version.txt | grep VERSION | cut -d= -f2)

log() {
echo "[$(date +%T)] $1" | tee -a "$LOG_FILE"
}

if [[ "$SRODOWISKO" != "staging" && "$SRODOWISKO" != "prod" ]]; then
echo "Blad: podaj 'staging' lub 'prod'"
exit 1
fi

log "=== Deploy v${WERSJA} do: ${SRODOWISKO} ==="

mkdir -p "deploy/${SRODOWISKO}"
log "Katalog deploy/${SRODOWISKO} gotowy"

log "Kopiuje pliki aplikacji..."
cp -v src/app.sh "deploy/${SRODOWISKO}/app.sh" 2>&1 | tee -a "$LOG_FILE"
cp -v  config/app.conf "deploy/${SRODOWISKO}/app.conf" 2>&1 | tee -a "$LOG_FILE"

log "Ustawiam uprawnienia..."
chmod 755 "deploy/${SRODOWISKO}/app.sh"
chmod 644 "deploy/${SRODOWISKO}/app.conf"
log "Uprawnienia ustawione: app.sh=755, app.conf=644"

cat > "deploy/${SRODOWISKO}/MANIFEST.txt" << EOF
Deploy: ${DATA}
Wersja: ${WERSJA}
Srodowisko: ${SRODOWISKO}
Uzytkownik: $(whoami)
Host: $(hostname)
EOF
log "Manifest zapisany"

log "Weryfikuje deploy..."
BLEDY=0
for plik in app.sh app.conf MANIFEST.txt; do
if [[ -f "deploy/${SRODOWISKO}/${plik}" ]]; then
log "	OK: ${plik}"
else
log "	BRAKUJE: ${plik}"
BLEDY=$((BLEDY + 1))
fi
done

if [[ $BLEDY -eq 0]]; then
log "=== Deploy zakonczony sukcesem ==="
exit 0
else
log "=== Deploy NIEUDANY: $BLEDY bledow ==="
exit 1
fi
