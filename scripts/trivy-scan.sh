#!/usr/bin/env bash
# =============================================================================
#  Standalone Trivy scan script — run locally before pushing
# =============================================================================
set -euo pipefail

IMAGE="${1:-prasadmp21/devsecops-demo:latest}"
SEVERITY="${2:-CRITICAL,HIGH}"
REPORTS_DIR="reports"

mkdir -p "$REPORTS_DIR"

echo "🔬 Scanning image: $IMAGE"
echo "   Severity: $SEVERITY"
echo ""

# ── Trivy image scan ──────────────────────────────────────────────────────
trivy image \
    --severity "$SEVERITY" \
    --ignore-unfixed \
    --format table \
    "$IMAGE"

# ── Save JSON report ──────────────────────────────────────────────────────
trivy image \
    --severity "$SEVERITY" \
    --ignore-unfixed \
    --format json \
    --output "$REPORTS_DIR/trivy-image-$(date +%Y%m%d-%H%M%S).json" \
    "$IMAGE"

echo ""
echo "📄 JSON report saved to $REPORTS_DIR/"

# ── Filesystem scan ───────────────────────────────────────────────────────
echo ""
echo "📂 Scanning filesystem: ./app"
trivy fs \
    --severity "$SEVERITY" \
    --ignore-unfixed \
    ./app

echo ""
echo "✅ Trivy scan complete."
