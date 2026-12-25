# Go App – End-to-End DevOps Project

A Go-based web application with an end-to-end DevOps workflow, demonstrating application development, Docker containerization, Kubernetes orchestration, AWS EKS deployment, Helm-based release management, and CI/CD automation using GitHub Actions.

## Architecture

```text
Developer
    |
    v
GitHub Repository
    |
    v
GitHub Actions (CI/CD)
    |
    +---- Build Go Application
    |
    +---- Run Tests & Code Quality
    |
    +---- Build Docker Image
    |
    v
Docker Hub
    |
    v
AWS EKS
    |
    +---- Kubernetes Deployment
    |
    +---- Kubernetes Service
    |
    +---- NGINX Ingress Controller
    |
    v
Go Application
```

## Tech Stack

| Category | Technologies |
|---|---|
| Application | Go (Golang), net/http |
| Containerization | Docker, Multi-stage Builds |
| Container Registry | Docker Hub |
| Orchestration | Kubernetes |
| Cloud Platform | AWS, Amazon EKS |
| Cluster Management | eksctl, AWS CLI |
| Package Management | Helm |
| Ingress | NGINX Ingress Controller |
| CI/CD | GitHub Actions |
| Version Control | Git, GitHub |

## Project Setup

### 1. Clone the Repository

```bash
git clone https://github.com/Chamindu24/go-app-Devops.git
cd go-app-Devops
```

### 2. Build and Run Locally

Build the Go application:

```bash
go build -o main .
```

Run the application:

```bash
./main
```

The application runs on port `8080`.

Access it at:

```text
http://localhost:8080
```

## Docker Containerization

### 1. Build the Docker Image

```bash
docker build -t chamindu24/go-app:v1 .
```

### 2. Run the Container

```bash
docker run -p 8080:8080 -it chamindu24/go-app:v1
```

Access the application at:

```text
http://localhost:8080
```

### 3. Push the Image to Docker Hub

```bash
docker push chamindu24/go-app:v1
```

## AWS EKS Deployment

### 1. Configure AWS CLI

```bash
aws configure
```

Configure your AWS credentials and preferred region using the appropriate AWS account.

### 2. Create an EKS Cluster

```bash
eksctl create cluster --name go-app-cluster --region us-east-1
```

### 3. Configure kubectl

```bash
aws eks update-kubeconfig --region us-east-1 --name go-app-cluster
```

Verify the cluster connection:

```bash
kubectl get nodes
```

## Kubernetes Deployment

Apply the Kubernetes manifests:

```bash
kubectl apply -f k8s/manifest/deployment.yaml
kubectl apply -f k8s/manifest/service.yaml
```

Check the deployment status:

```bash
kubectl get pods
kubectl get services
```

### NGINX Ingress

Check the Ingress resources:

```bash
kubectl get ingress
```

Check the NGINX Ingress controller:

```bash
kubectl get pods -n ingress-nginx
```

## Helm Deployment

### 1. Verify Helm Installation

```bash
helm version
```

### 2. Create a Helm Chart

```bash
helm create go-app-chart
```

### 3. Install the Helm Release

```bash
helm install go-app go-app-chart
```

### 4. Verify the Release

```bash
helm list
```

### 5. Uninstall the Release

```bash
helm uninstall go-app
```

## CI/CD Pipeline

GitHub Actions automates the application build, testing, code quality checks, Docker image creation, and deployment configuration updates.

The pipeline follows these stages:

1. **Build:** Compile the Go application.
2. **Test:** Execute Go tests.
3. **Code Quality:** Analyze the source code using golangci-lint.
4. **Docker Build & Push:** Build a Docker image and publish it to Docker Hub using a unique GitHub Actions run ID as its image tag.
5. **Helm Update:** Automatically update the Docker image tag in the Helm chart's `values.yaml` file.

### Trigger the Pipeline

Commit and push changes to the `main` branch:

```bash
git add .
git commit -m "Update application and CI pipeline"
git push origin main
```

GitHub Actions automatically runs the workflow when the configured trigger conditions are met.

## Useful Commands

| Purpose | Command |
|---|---|
| Check Go version | `go version` |
| Check Docker images | `docker images` |
| Check running containers | `docker ps` |
| Check Kubernetes nodes | `kubectl get nodes` |
| Check Kubernetes pods | `kubectl get pods` |
| Check services | `kubectl get svc` |
| Check Ingress | `kubectl get ingress` |
| Check Helm releases | `helm list` |
| Check EKS clusters | `eksctl get cluster` |

## Project Structure

```text
go-app-Devops/
├── .github/
│   └── workflows/
│       └── ci.yml
├── helm/
│   └── go-app-chart/
│       ├── templates/
│       └── values.yaml
├── k8s/
│   └── manifest/
│       ├── deployment.yaml
│       └── service.yaml
├── static/
├── main.go
├── Dockerfile
├── go.mod
└── README.md
```

*The structure above is illustrative; adjust it to match the actual files in your repository.*

## Learning Objectives

- Build and run a Go web application.
- Containerize applications using multi-stage Docker builds.
- Publish container images to Docker Hub.
- Deploy containerized applications to AWS EKS.
- Manage application deployments using Kubernetes.
- Configure application routing with NGINX Ingress.
- Package and manage Kubernetes applications using Helm.
- Automate build, testing, and image publishing with GitHub Actions.

## Author

**Chamindu Sathsara**

GitHub: [@Chamindu24](https://github.com/Chamindu24)

---

*This project is developed as a hands-on learning project to explore modern DevOps practices and cloud-native application deployment.*