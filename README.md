# 🔒 DevSecOps Pipeline

> Automated **DevSecOps CI/CD Pipeline** using Jenkins, SonarQube, Trivy, Docker, Bandit, and Safety for secure software delivery.

---

## 📌 Overview

This project demonstrates a complete **DevSecOps pipeline** that integrates:

- Continuous Integration & Deployment (CI/CD)
- Static Application Security Testing (SAST)
- Dependency Vulnerability Scanning
- Docker Image Security Scanning
- Automated Quality Gates
- Secure Deployment Workflow

The pipeline automatically scans code, checks dependencies, performs quality analysis, builds Docker images, scans them for vulnerabilities, and blocks deployment if security issues are detected.

---

## 🚀 Features

- Jenkins-based CI/CD pipeline
- SonarQube code quality analysis
- Trivy container vulnerability scanning
- Bandit Python security scanning
- Safety dependency CVE checks
- Dockerized application deployment
- Automated testing & coverage reports
- Deployment blocking on HIGH/CRITICAL vulnerabilities
- GitHub integration

---

## 🛠️ Tech Stack

| Technology | Purpose |
|------------|---------|
| Jenkins | CI/CD Automation |
| SonarQube | Code Quality & Security |
| Trivy | Vulnerability Scanning |
| Docker | Containerization |
| Bandit | Python SAST |
| Safety | Dependency Security Check |
| Flask | Sample Application |
| PostgreSQL | SonarQube Database |

---

## 📐 Pipeline Workflow

```text
Developer Pushes Code
        ↓
GitHub Repository
        ↓
Jenkins Pipeline Triggered
        ↓
Code Checkout
        ↓
Install Dependencies
        ↓
Run Unit Tests
        ↓
Bandit Security Scan
        ↓
Safety Dependency Scan
        ↓
SonarQube Analysis
        ↓
Quality Gate Validation
        ↓
Docker Image Build
        ↓
Trivy Image Scan
        ↓
Push Docker Image
        ↓
Deployment
```

---

## 📂 Project Structure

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
└── .github/workflows/
    └── devsecops.yml
```

---

## ⚙️ Installation & Setup

### 1️⃣ Clone Repository

```bash
git clone https://github.com/your-username/devsecops-pipeline.git

cd devsecops-pipeline
```

---

### 2️⃣ Start the Project

```bash
docker compose up -d
```

---

### 3️⃣ Configure Environment Variables

Create a `.env` file:

```env
DOCKERHUB_USERNAME=your_username
DOCKERHUB_PASSWORD=your_password
SONAR_TOKEN=your_sonarqube_token
```

---

### 4️⃣ Access Services

| Service | URL |
|---------|-----|
| Jenkins | http://localhost:8080 |
| SonarQube | http://localhost:9000 |
| Flask App | http://localhost:5000 |

---

## 🔐 Security Checks Included

### ✔ Bandit Scan
Detects:
- Hardcoded credentials
- SQL injection risks
- Unsafe Python functions

### ✔ Safety Scan
Checks Python dependencies for:
- Known CVEs
- Vulnerable packages

### ✔ SonarQube Analysis
Performs:
- Code quality checks
- Security hotspot analysis
- Coverage validation

### ✔ Trivy Scan
Scans:
- Docker images
- File systems
- OS package vulnerabilities

---

## 📊 Reports Generated

| Report | Format |
|--------|--------|
| Bandit Report | JSON |
| Safety Report | JSON |
| Coverage Report | XML |
| Test Results | XML |
| Trivy Scan Report | JSON |

---

## ▶️ Useful Commands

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

### Run Safety Check

```bash
safety check -r app/requirements.txt
```

### Run Trivy Scan

```bash
trivy image image-name
```

---

## 📷 Screenshots to Add

You can add:
- Jenkins Pipeline Output
- SonarQube Dashboard
- Trivy Scan Results
- Docker Containers Running
- Flask Application UI


## 🤝 Contributing

Contributions are welcome.

1. Fork the repository
2. Create a new branch
3. Commit changes
4. Push changes
5. Create Pull Request


