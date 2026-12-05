#!/bin/sh
# CarinthiaMesh add-on loader, not part of CoreScope.
# Adds one script tag to the image's own index.html, then starts CoreScope as usual.
F=/app/public/index.html
if [ -f /app/public/schema-badge.js ] && [ -f "$F" ] && ! grep -q 'schema-badge.js' "$F"; then
  sed -i 's#</body>#<script src="schema-badge.js?v=__BUST__"></script></body>#' "$F" || true
fi
exec /entrypoint.sh "$@"
