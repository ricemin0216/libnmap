#!/usr/bin/env bash
set -euo pipefail
log() { printf '[policyguard-ci] %s\n' "$*"; }
log "node-libnmap: install nmap; repo tests scan external scanme.nmap.org, run localhost scan check instead"
sudo apt-get update -qq && sudo apt-get install -y -qq nmap
npm ci || npm install --no-audit --no-fund
node - <<'JS'
const nmap = require('./');
const timer = setTimeout(() => { console.error('timeout'); process.exit(2); }, 60000);
nmap.scan({ range: ['127.0.0.1'], ports: '22' }, (err, report) => {
  clearTimeout(timer);
  if (err) { console.error('scan error:', err.message || err); process.exit(1); }
  if (!report || typeof report !== 'object') { console.error('bad report'); process.exit(1); }
  console.log('localhost scan ok:', Object.keys(report));
  process.exit(0);
});
JS
if command -v syft >/dev/null 2>&1; then
  log "generating SBOM"
  syft dir:. -o cyclonedx-json=sbom.cdx.json
else
  log "syft not installed; SBOM step skipped"
fi
log "done"
