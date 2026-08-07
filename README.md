 DevSecOps Pipeline

Automated **DevSecOps CI/CD Pipeline** using Jenkins, SonarQube, Trivy, Docker, Bandit, and Safety to enable secure software delivery through continuous integration, automated security testing, and deployment.

# Overview

This project demonstrates a complete **DevSecOps CI/CD pipeline** that integrates security at every stage of the software development lifecycle. It automates code analysis, vulnerability detection, container security scanning, quality validation, and deployment while preventing insecure builds from reaching production.

The pipeline includes:

* Continuous Integration & Continuous Deployment (CI/CD)
* Static Application Security Testing (SAST)
* Dependency Vulnerability Scanning
* Container Image Security Scanning
* Automated Code Quality Checks
* Secure Deployment Workflow

---

# Features

* Automated Jenkins CI/CD pipeline
* Source code quality analysis using SonarQube
* Python security scanning with Bandit
* Dependency vulnerability scanning using Safety
* Docker image security scanning with Trivy
* Automated unit testing and code coverage
* Quality Gate validation before deployment
* Deployment blocked on HIGH and CRITICAL vulnerabilities
* GitHub integration for automated builds

---

# Technology Stack

| Technology | Purpose                            |
| ---------- | ---------------------------------- |
| Jenkins    | CI/CD Automation                   |
| SonarQube  | Code Quality & Security Analysis   |
| Trivy      | Container Vulnerability Scanning   |
| Docker     | Application Containerization       |
| Bandit     | Python Static Security Analysis    |
| Safety     | Dependency Vulnerability Detection |
| Flask      | Sample Python Application          |
| PostgreSQL | SonarQube Database                 |

---

# Pipeline Workflow

```text
Developer Pushes Code
        │
        ▼
GitHub Repository
        │
        ▼
Jenkins Pipeline Triggered
        │
        ▼
Checkout Source Code
        │
        ▼
Install Dependencies
        │
        ▼
Run Unit Tests
        │
        ▼
Bandit Security Scan
        │
        ▼
Safety Dependency Scan
        │
        ▼
SonarQube Analysis
        │
        ▼
Quality Gate Validation
        │
        ▼
Docker Image Build
        │
        ▼
Trivy Image Scan
        │
        ▼
Push Docker Image
        │
        ▼
Application Deployment
```

---

# Project Structure

```bash
devsecops-pipeline/
│
├── Jenkinsfile
├── docker-compose.yml
├── .env
│
├── app/
│   ├── app.py
│   ├── requirements.txt
│   ├── Dockerfile
│   └── tests/
│
├── jenkins/
│   ├── Dockerfile
│   ├── plugins.txt
│   └── casc.yaml
│
├── sonarqube/
│   └── sonar-project.properties
│
├── trivy/
│   ├── trivy.yaml
│   └── secret.yaml
│
├── scripts/
│   ├── setup.sh
│   └── trivy-scan.sh
│
└── .github/
    └── workflows/
        └── devsecops.yml
```

---

# Installation and Setup

## Clone the Repository

```bash
git clone https://github.com/your-username/devsecops-pipeline.git
cd devsecops-pipeline
```

---

## Start the Environment

```bash
docker compose up -d
```

---

## Configure Environment Variables

Create a `.env` file:

```env
DOCKERHUB_USERNAME=your_username
DOCKERHUB_PASSWORD=your_password
SONAR_TOKEN=your_sonarqube_token
```

---

## Access the Services

| Service           | URL                   |
| ----------------- | --------------------- |
| Jenkins           | http://localhost:8080 |
| SonarQube         | http://localhost:9000 |
| Flask Application | http://localhost:5000 |

---

# Security Checks

## Bandit

Performs Python static security analysis to detect:

* Hardcoded credentials
* SQL injection risks
* Unsafe function usage
* Common Python security issues

### Safety

Scans Python dependencies for:

* Known CVEs
* Vulnerable packages
* Outdated dependencies

### SonarQube

Performs:

* Code quality analysis
* Security hotspot detection
* Code smell identification
* Coverage validation

### Trivy

Scans:

* Docker images
* File systems
* Operating system packages
* Known vulnerabilities

---

# Reports Generated

| Report            | Format |
| ----------------- | ------ |
| Bandit Report     | JSON   |
| Safety Report     | JSON   |
| Unit Test Results | XML    |
| Coverage Report   | XML    |
| Trivy Scan Report | JSON   |

---

# Useful Commands

### Start Containers

```bash
docker compose up -d
```

### Stop Containers

```bash
docker compose down
```

### View Logs

```bash
docker compose logs -f
```

### Run Bandit Scan

```bash
bandit -r app/
```

### Run Safety Scan

```bash
safety check -r app/requirements.txt
```

### Run Trivy Scan

```bash
trivy image <image-name>
```

---

# Screenshots

Consider adding the following screenshots to demonstrate the pipeline:

* Jenkins Pipeline Execution
* SonarQube Dashboard
* Bandit Scan Report
* Safety Scan Report
* Trivy Scan Results
* Running Docker Containers
* Flask Application Interface

---

# Contributing

Contributions are welcome.

1. Fork the repository.
2. Create a feature branch.
3. Commit your changes.
4. Push the branch to your fork.
5. Open a Pull Request.
