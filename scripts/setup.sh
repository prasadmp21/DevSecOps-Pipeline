#!/usr/bin/env bash
# =============================================================================
#  DevSecOps Pipeline — Setup Script
#  GitHub: https://github.com/prasadmp21/devsecops-pipeline
# =============================================================================
set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; NC='\033[0m'

print_banner() {
cat << 'EOF'
  ____             ____            ___
 |  _ \  _____   / ___|  ___  ___|  _ \ _ __  ___
 | | | |/ _ \ \ / \___ \/ _ \/ __| | | | '_ \/ __|
 | |_| |  __/\ V /  ___) |  __/ (__| |_| | |_) \__ \
 |____/ \___| \_/  |____/ \___|\___|____/| .__/|___/
                                         |_|
        Jenkins + Trivy + SonarQube Pipeline
EOF
}

log()     { echo -e "${GREEN}[✓]${NC} $*"; }
info()    { echo -e "${BLUE}[ℹ]${NC} $*"; }
warn()    { echo -e "${YELLOW}[⚠]${NC} $*"; }
error()   { echo -e "${RED}[✗]${NC} $*"; exit 1; }
section() { echo -e "\n${CYAN}════════ $* ════════${NC}"; }

# ── Check prerequisites ───────────────────────────────────────────────────
check_prerequisites() {
    section "Checking Prerequisites"
    local missing=()

    command -v docker      >/dev/null 2>&1 || missing+=("docker")
    command -v docker-compose >/dev/null 2>&1 || \
        docker compose version >/dev/null 2>&1 || missing+=("docker-compose")
    command -v git         >/dev/null 2>&1 || missing+=("git")
    command -v curl        >/dev/null 2>&1 || missing+=("curl")

    if [ ${#missing[@]} -gt 0 ]; then
        error "Missing required tools: ${missing[*]}. Please install them first."
    fi

    log "All prerequisites satisfied"

    # Check Docker daemon
    docker info >/dev/null 2>&1 || error "Docker daemon is not running. Start Docker first."
    log "Docker daemon is running"
}

# ── Set kernel parameters (required for SonarQube) ───────────────────────
configure_kernel() {
    section "Configuring Kernel Parameters"
    if [[ "$(uname -s)" == "Linux" ]]; then
        current_vm=$(sysctl -n vm.max_map_count 2>/dev/null || echo 0)
        if [ "$current_vm" -lt 262144 ]; then
            warn "Setting vm.max_map_count=262144 (required for Elasticsearch/SonarQube)"
            sudo sysctl -w vm.max_map_count=262144 || \
                warn "Could not set vm.max_map_count automatically. Run: sudo sysctl -w vm.max_map_count=262144"
        else
            log "vm.max_map_count is already sufficient ($current_vm)"
        fi
    else
        warn "Non-Linux OS detected. Skipping kernel parameter configuration."
        warn "If SonarQube fails, see: https://www.elastic.co/guide/en/elasticsearch/reference/current/vm-max-map-count.html"
    fi
}

# ── Create .env file ──────────────────────────────────────────────────────
create_env() {
    section "Creating .env File"
    if [ -f ".env" ]; then
        warn ".env already exists — skipping creation"
        return
    fi

    cat > .env << 'ENVEOF'
# Docker Hub
DOCKERHUB_USERNAME=prasadmp21
DOCKERHUB_PASSWORD=your_dockerhub_password_here

# SonarQube
SONAR_TOKEN=your_sonarqube_token_here
SONAR_HOST_URL=http://localhost:9000

# Jenkins
JENKINS_ADMIN_PASSWORD=admin123
ENVEOF

    warn ".env created — EDIT IT with your real credentials before running the pipeline!"
    log ".env file created at $(pwd)/.env"
}

# ── Start the stack ───────────────────────────────────────────────────────
start_stack() {
    section "Starting DevSecOps Stack"
    info "Pulling and building images (this may take a few minutes)..."

    docker compose up -d --build

    log "Stack started. Waiting for services to become healthy..."
}

# ── Wait for services ─────────────────────────────────────────────────────
wait_for_services() {
    section "Waiting for Services"

    # Wait for SonarQube
    info "Waiting for SonarQube to be ready (up to 3 minutes)..."
    local retries=36
    while [ $retries -gt 0 ]; do
        status=$(curl -s http://localhost:9000/api/system/status | grep -o '"status":"[^"]*"' || echo "")
        if echo "$status" | grep -q "UP"; then
            log "SonarQube is UP ✓"
            break
        fi
        retries=$((retries - 1))
        sleep 5
        echo -n "."
    done
    [ $retries -le 0 ] && warn "SonarQube did not become ready in time. Check logs: docker compose logs sonarqube"

    # Wait for Jenkins
    info "Waiting for Jenkins to be ready (up to 3 minutes)..."
    retries=36
    while [ $retries -gt 0 ]; do
        if curl -s http://localhost:8080/login | grep -q "Jenkins"; then
            log "Jenkins is UP ✓"
            break
        fi
        retries=$((retries - 1))
        sleep 5
        echo -n "."
    done
    [ $retries -le 0 ] && warn "Jenkins did not become ready in time. Check logs: docker compose logs jenkins"
}

# ── Print access info ─────────────────────────────────────────────────────
print_access_info() {
    section "Access Information"
    echo ""
    echo -e "  ${GREEN}Jenkins${NC}    →  http://localhost:8080"
    echo -e "              Username: admin"
    echo -e "              Password: admin123  (set in jenkins/casc.yaml)"
    echo ""
    echo -e "  ${GREEN}SonarQube${NC}  →  http://localhost:9000"
    echo -e "              Username: admin"
    echo -e "              Password: admin  (change on first login)"
    echo ""
    echo -e "  ${GREEN}Demo App${NC}   →  http://localhost:5000"
    echo ""
    echo -e "  ${YELLOW}Next Steps:${NC}"
    echo "  1. Edit .env with your real credentials"
    echo "  2. Create a SonarQube token: http://localhost:9000/account/security"
    echo "  3. Add credentials in Jenkins: http://localhost:8080/credentials"
    echo "  4. Push code to GitHub and trigger the pipeline"
    echo ""
}

# ── Main ──────────────────────────────────────────────────────────────────
main() {
    print_banner
    check_prerequisites
    configure_kernel
    create_env
    start_stack
    wait_for_services
    print_access_info
    log "Setup complete! 🎉"
}

main "$@"
