#!/usr/bin/env bash
#
# Deploy (run ON the server):  cd ~/reverb-hub && bash scripts/deploy.sh
# (AIMS box, as root:  sudo -u reverbhub bash /opt/reverb-hub/scripts/deploy.sh)
# Pulls main, installs PHP deps, re-caches config and restarts Reverb
# (systemd brings it back up). No database, no frontend build.
#
set -euo pipefail

# Braces: bash reads the whole script before git reset can rewrite this file.
{

cd "$(dirname "${BASH_SOURCE[0]}")/.."

# The AIMS box runs this as `reverbhub`, whose PATH has PHP 8.2 and no composer:
# use cPanel's PHP 8.4 and the composer under /home/aimstradetwoadm/bin there.
# Override with PHP=... COMPOSER_BIN=... ; elsewhere the PATH ones are used.
PHP="${PHP:-$( [ -x /opt/cpanel/ea-php84/root/usr/bin/php ] && echo /opt/cpanel/ea-php84/root/usr/bin/php || command -v php )}"
COMPOSER_BIN="${COMPOSER_BIN:-$(command -v composer || echo /home/aimstradetwoadm/bin/composer)}"

git fetch -q origin main
git reset -q --hard origin/main

"$PHP" "$COMPOSER_BIN" install --no-dev --no-interaction --prefer-dist --optimize-autoloader
"$PHP" artisan config:cache
"$PHP" artisan reverb:restart

echo "==> Deployed $(git rev-parse --short HEAD)"
exit
}
