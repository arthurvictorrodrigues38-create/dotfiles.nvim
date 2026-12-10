#!/bin/sh

SCRIPT="/tmp/shebang-invalid.sh"

printf '%s\n' '#!/bin/bashx' 'echo teste' > "$SCRIPT"
chmod +x "$SCRIPT"

if "$SCRIPT" 2>/dev/null; then
    echo "FALHA: shebang inválido foi aceito."
    exit 1
else
    echo "OK: shebang inválido detectado."
fi

rm -f "$SCRIPT"
