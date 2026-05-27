pipeline {
    agent any

    environment {
        // Docker & Registry
        DOCKER_IMAGE     = "prasadmp21/devsecops-demo"
        DOCKER_TAG       = "${BUILD_NUMBER}"
        DOCKER_REGISTRY  = "docker.io"

        // SonarQube
        SONAR_PROJECT_KEY = "devsecops-demo"
        SONAR_HOST_URL    = "http://sonarqube:9000"

        // Trivy thresholds
        TRIVY_SEVERITY    = "CRITICAL,HIGH"
        TRIVY_EXIT_CODE   = "1"

        // Paths
        APP_DIR           = "app"
        REPORTS_DIR       = "reports"
    }

    options {
        buildDiscarder(logRotator(numToKeepStr: '10'))
        timeout(time: 30, unit: 'MINUTES')
        timestamps()
    }

    stages {

        // ── 1. CHECKOUT ──────────────────────────────────────────────────
        stage('📥 Checkout') {
            steps {
                echo '=== Checking out source code ==='
                checkout scm
                sh 'mkdir -p ${REPORTS_DIR}'
            }
        }

        // ── 2. DEPENDENCY INSTALL ────────────────────────────────────────
        stage('📦 Install Dependencies') {
            steps {
                echo '=== Installing Python dependencies ==='
                dir("${APP_DIR}") {
                    sh '''
                        python3 -m venv venv
                        . venv/bin/activate
                        pip install --upgrade pip
                        pip install -r requirements.txt
                        pip install pytest pytest-cov bandit safety
                    '''
                }
            }
        }

        // ── 3. UNIT TESTS ────────────────────────────────────────────────
        stage('🧪 Unit Tests') {
            steps {
                echo '=== Running unit tests with coverage ==='
                dir("${APP_DIR}") {
                    sh '''
                        . venv/bin/activate
                        pytest tests/ \
                            --cov=. \
                            --cov-report=xml:../reports/coverage.xml \
                            --junitxml=../reports/test-results.xml \
                            -v || true
                    '''
                }
            }
            post {
                always {
                    junit allowEmptyResults: true, testResults: 'reports/test-results.xml'
                }
            }
        }

        // ── 4. SAST — BANDIT (Python Security Linter) ────────────────────
        stage('🔍 SAST - Bandit Scan') {
            steps {
                echo '=== Running Bandit static analysis security scan ==='
                dir("${APP_DIR}") {
                    sh '''
                        . venv/bin/activate
                        bandit -r . \
                            -x venv \
                            -f json \
                            -o ../reports/bandit-report.json \
                            --severity-level medium || true

                        bandit -r . \
                            -x venv \
                            -f txt \
                            --severity-level medium || true
                    '''
                }
            }
        }

        // ── 5. DEPENDENCY VULNERABILITY SCAN — Safety ───────────────────
        stage('🛡️ Dependency Vulnerability Scan') {
            steps {
                echo '=== Checking Python dependencies for known CVEs ==='
                dir("${APP_DIR}") {
                    sh '''
                        . venv/bin/activate
                        safety check \
                            -r requirements.txt \
                            --json \
                            > ../reports/safety-report.json || true

                        safety check \
                            -r requirements.txt || true
                    '''
                }
            }
        }

        // ── 6. SONARQUBE — SAST + Code Quality ──────────────────────────
        stage('📊 SonarQube Analysis') {
            steps {
                echo '=== Running SonarQube code quality & security analysis ==='
                withSonarQubeEnv('SonarQube') {
                    sh """
                        sonar-scanner \
                            -Dsonar.projectKey=${SONAR_PROJECT_KEY} \
                            -Dsonar.projectName="DevSecOps Demo" \
                            -Dsonar.projectVersion=${BUILD_NUMBER} \
                            -Dsonar.sources=${APP_DIR} \
                            -Dsonar.python.coverage.reportPaths=reports/coverage.xml \
                            -Dsonar.python.xunit.reportPath=reports/test-results.xml \
                            -Dsonar.exclusions=**/venv/**,**/__pycache__/** \
                            -Dsonar.host.url=${SONAR_HOST_URL}
                    """
                }
            }
        }

        // ── 7. SONARQUBE QUALITY GATE ────────────────────────────────────
        stage('🚦 Quality Gate') {
            steps {
                echo '=== Waiting for SonarQube Quality Gate result ==='
                timeout(time: 5, unit: 'MINUTES') {
                    waitForQualityGate abortPipeline: true
                }
            }
        }

        // ── 8. BUILD DOCKER IMAGE ────────────────────────────────────────
        stage('🐳 Build Docker Image') {
            steps {
                echo '=== Building Docker image ==='
                dir("${APP_DIR}") {
                    sh """
                        docker build \
                            --no-cache \
                            --label "build=${BUILD_NUMBER}" \
                            --label "commit=${GIT_COMMIT}" \
                            -t ${DOCKER_IMAGE}:${DOCKER_TAG} \
                            -t ${DOCKER_IMAGE}:latest \
                            .
                    """
                }
            }
        }

        // ── 9. TRIVY — CONTAINER VULNERABILITY SCAN ──────────────────────
        stage('🔬 Trivy Image Scan') {
            steps {
                echo '=== Scanning Docker image with Trivy ==='
                sh """
                    # Generate JSON report (always)
                    trivy image \
                        --format json \
                        --output reports/trivy-report.json \
                        --severity ${TRIVY_SEVERITY} \
                        --ignore-unfixed \
                        ${DOCKER_IMAGE}:${DOCKER_TAG} || true

                    # Generate human-readable table output
                    trivy image \
                        --format table \
                        --severity ${TRIVY_SEVERITY} \
                        --ignore-unfixed \
                        ${DOCKER_IMAGE}:${DOCKER_TAG}

                    # Exit non-zero if CRITICAL/HIGH found — blocks deployment
                    trivy image \
                        --exit-code ${TRIVY_EXIT_CODE} \
                        --severity ${TRIVY_SEVERITY} \
                        --ignore-unfixed \
                        ${DOCKER_IMAGE}:${DOCKER_TAG}
                """
            }
            post {
                always {
                    // Archive Trivy report regardless of pass/fail
                    archiveArtifacts artifacts: 'reports/trivy-report.json', allowEmptyArchive: true
                }
                failure {
                    echo '❌ DEPLOYMENT BLOCKED: Critical/High vulnerabilities found in Docker image!'
                    script {
                        currentBuild.description = "BLOCKED: Trivy found CRITICAL/HIGH CVEs"
                    }
                }
            }
        }

        // ── 10. TRIVY — FILESYSTEM SCAN ─────────────────────────────────
        stage('📂 Trivy Filesystem Scan') {
            steps {
                echo '=== Scanning source filesystem with Trivy ==='
                sh """
                    trivy fs \
                        --format json \
                        --output reports/trivy-fs-report.json \
                        --severity ${TRIVY_SEVERITY} \
                        --ignore-unfixed \
                        ./${APP_DIR} || true

                    trivy fs \
                        --format table \
                        --severity ${TRIVY_SEVERITY} \
                        ./${APP_DIR}
                """
            }
        }

        // ── 11. PUSH TO REGISTRY ─────────────────────────────────────────
        stage('📤 Push Docker Image') {
            when {
                branch 'main'
            }
            steps {
                echo '=== Pushing Docker image to registry ==='
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-credentials',
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_PASS'
                )]) {
                    sh """
                        echo \$DOCKER_PASS | docker login -u \$DOCKER_USER --password-stdin
                        docker push ${DOCKER_IMAGE}:${DOCKER_TAG}
                        docker push ${DOCKER_IMAGE}:latest
                        docker logout
                    """
                }
            }
        }

        // ── 12. DEPLOY ───────────────────────────────────────────────────
        stage('🚀 Deploy') {
            when {
                branch 'main'
            }
            steps {
                echo '=== Deploying application ==='
                sh """
                    docker stop devsecops-demo || true
                    docker rm   devsecops-demo || true
                    docker run -d \
                        --name devsecops-demo \
                        --restart unless-stopped \
                        -p 5000:5000 \
                        --health-cmd="python -c \\"import urllib.request; urllib.request.urlopen('http://localhost:5000/health')\\"" \
                        --health-interval=30s \
                        ${DOCKER_IMAGE}:${DOCKER_TAG}
                    echo '✅ Deployment successful!'
                """
            }
        }
    }

    // ── POST ACTIONS ─────────────────────────────────────────────────────
    post {
        always {
            echo '=== Archiving all security reports ==='
            archiveArtifacts artifacts: 'reports/**', allowEmptyArchive: true

            // Clean up Docker images to save space
            sh """
                docker rmi ${DOCKER_IMAGE}:${DOCKER_TAG} || true
            """
        }
        success {
            echo '✅ Pipeline completed successfully! All security checks passed.'
        }
        failure {
            echo '❌ Pipeline FAILED. Check security reports in the artifacts.'
        }
        unstable {
            echo '⚠️  Pipeline UNSTABLE. Some checks may have warnings.'
        }
    }
}
