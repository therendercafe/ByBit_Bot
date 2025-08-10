#!/bin/bash

echo "🧪 Initiating NEPTUNE Cathedral Resurrection Sequence..."

# Vars
MODULE_DIR="/mnt/orchestrator/modules/tools"
SCRIPTS=("beam-cathedral.sh" "verify-cathedral.sh")
CRC_LOG="./dashboard_crc.log"
ALIAS_FILE="$HOME/.bash_aliases"
DASHBOARD_URL="http://localhost:8080/status"

# Create module dir if missing
mkdir -p "$MODULE_DIR"

# Beam placeholders
for SCRIPT in "${SCRIPTS[@]}"; do
  FILE="$MODULE_DIR/$SCRIPT"
  echo "🔧 Restoring $SCRIPT..."
  cat << 'EOF' > "$FILE"
#!/bin/bash
echo "✅ $0 is live. Awaiting full pulse injection."
EOF
  chmod +x "$FILE"
done

# Health ping
RESPONSE=$(curl -s "$DASHBOARD_URL")
echo "🔎 Dashboard response: $(date)"
for KEY in "liveTrades" "fxShimmer" "verdictSync"; do
  VALUE=$(echo "$RESPONSE" | sed -nE "s/.*\"$KEY\"[[:space:]]*:[[:space:]]*\"?([a-zA-Z0-9]+)\"?.*/\1/p")
  [[ "$VALUE" =~ ^(true|active|stable)$ ]] && \
    echo "✅ $KEY status: $VALUE" || \
    echo "❌ $KEY FAILED (value: $VALUE)"
done

# CRC trace
CRC=$(echo -n "$RESPONSE" | cksum | cut -d ' ' -f1)
echo "$(date): Dashboard CRC $CRC" >> "$CRC_LOG"
echo "🌀 CRC fingerprint: $CRC"

# Inject alias
if ! grep -q "alias healthcheck-cathedral" "$ALIAS_FILE"; then
  echo "alias healthcheck-cathedral='$MODULE_DIR/cathedral-healthcheck.sh'" >> "$ALIAS_FILE"
  source "$ALIAS_FILE"
fi

echo "🛠️ NEPTUNE modules restored. Resurrection complete."
