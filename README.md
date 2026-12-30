# Go Web App – End-to-End DevOps Project

A Go web application taken from local development to Amazon EKS, using Docker, Terraform, Kubernetes, Helm, GitHub Actions and Argo CD.

![Architecture diagram](screenshots/architecture%20diagram.png)

## Contents

- [How it works](#how-it-works)
- [Tech stack](#tech-stack)
- [Project structure](#project-structure)
- [Run locally](#run-locally)
- [Docker](#docker)
- [Infrastructure with Terraform](#infrastructure-with-terraform)
- [Deploy with Kubernetes manifests](#deploy-with-kubernetes-manifests)
- [NGINX Ingress](#nginx-ingress)
- [Deploy with Helm](#deploy-with-helm)
- [CI with GitHub Actions](#ci-with-github-actions)
- [CD with Argo CD](#cd-with-argo-cd)
- [Troubleshooting](#troubleshooting)
- [Clean up](#clean-up)

## How it works

1. A push to `main` starts GitHub Actions.
2. The pipeline builds, tests and lints the code.
3. It pushes a Docker image to Docker Hub, tagged with the workflow run ID.
4. It commits that tag to the Helm chart's `values.yaml`.
5. Argo CD syncs the chart to the EKS cluster.

## Tech stack

| Area | Tools |
|---|---|
| Application | Go 1.22.5, `net/http` |
| Containers | Docker (multi-stage build, Distroless), Docker Hub |
| Infrastructure | Terraform, AWS VPC, Amazon EKS, AWS CLI, eksctl |
| Orchestration | Kubernetes, Helm, NGINX Ingress Controller |
| CI/CD | GitHub Actions, golangci-lint, Argo CD |

## Project structure

```text
go-app-Devops/
├── .github/workflows/ci.yml
├── eks-terraform/        # providers.tf, variables.tf, main.tf, outputs.tf
├── helm/go-app-chart/    # Chart.yaml, values.yaml, templates/
├── k8s/manifests/        # deployment.yml, service.yml, ingress.yml
├── screenshots/
├── static/               # home, courses, about, contact pages
├── main.go
├── main_test.go
├── Dockerfile
└── go.mod
```

## Run locally

```bash
git clone https://github.com/Chamindu24/go-app-Devops.git
cd go-app-Devops
go test ./...
go run main.go
```

Open `http://localhost:8080`. It redirects to `/home`. Other pages: `/courses`, `/about`, `/contact`.

## Docker

The Dockerfile compiles the app in a `golang:1.22.5` stage, then copies only the binary and `static/` into a Distroless image. Build tools are left out of the final image.

```bash
docker build -t chamindu24/go-app:v1 .
docker run -p 8080:8080 -it chamindu24/go-app:v1
docker push chamindu24/go-app:v1
```

EKS worker nodes here are AMD64. On an Apple Silicon Mac, build for that platform:

```bash
docker buildx build --platform linux/amd64 -t chamindu24/go-app:v1 --push .
```

## Infrastructure with Terraform

| Resource | Configuration |
|---|---|
| Region | `us-east-1` |
| VPC | `10.0.0.0/16`, two public subnets, no NAT gateway |
| Cluster | `go-app-cluster`, Kubernetes 1.37 |
| Nodes | One `t3.large`, On-Demand |
| Add-ons | VPC CNI, CoreDNS, kube-proxy, EKS Pod Identity Agent |

```bash
aws configure --profile dev-go-user
export AWS_PROFILE=dev-go-user
aws sts get-caller-identity

cd eks-terraform
terraform init
terraform validate
terraform plan
terraform apply

aws eks update-kubeconfig --region us-east-1 --name go-app-cluster
kubectl get nodes -o wide
cd ..
```

On macOS, install Terraform with `brew tap hashicorp/tap && brew install hashicorp/tap/terraform`.

> These resources cost money while they run. See [Clean up](#clean-up).

![EKS cluster](screenshots/clusters-aws.png)
![VPC](screenshots/vpc-aws.png)
![EC2 worker nodes](screenshots/ec2-aws.png)

## Deploy with Kubernetes manifests

```bash
kubectl apply -f k8s/manifests/deployment.yml
kubectl apply -f k8s/manifests/service.yml
kubectl apply -f k8s/manifests/ingress.yml
kubectl get pods,svc,ingress
```

The Service is `ClusterIP` (port 80 to container port 8080), so outside traffic reaches it through the Ingress.

![Kubernetes services](screenshots/get-svc.png)

## NGINX Ingress

```bash
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.11.1/deploy/static/provider/aws/deploy.yaml
kubectl get pods -n ingress-nginx
kubectl get svc -n ingress-nginx
```

The controller creates an AWS load balancer. The Ingress routes the host `go-app.local`, so map it locally:

```bash
nslookup <load-balancer-dns-name>
sudo nano /etc/hosts
# add: <load-balancer-ip>  go-app.local
```

Open `http://go-app.local`. Load balancer IPs can change, so this mapping is for testing only.

![AWS load balancer](screenshots/load-balancer.png)
![App at go-app.local](screenshots/go-app.local.png)
![Access check](screenshots/inip.png)

> The community `ingress-nginx` project has been retired and no longer gets security fixes. It is used here for learning.

## Deploy with Helm

Use either the raw manifests or Helm, not both. If you applied the manifests, remove them first:

```bash
kubectl delete -f k8s/manifests/
helm install go-app ./helm/go-app-chart
helm list
```

To apply changes later:

```bash
helm upgrade go-app ./helm/go-app-chart
```

## CI with GitHub Actions

| Job | What it does |
|---|---|
| `build` | Builds the app and runs `go test ./...` |
| `code-quality` | Runs golangci-lint |
| `push` | Builds and pushes the image, after the two jobs above pass |
| `update-newtag-in-helm-chart` | Commits the new image tag to `values.yaml` |

Add these repository secrets under **Settings → Secrets and variables → Actions**:

- `DOCKERHUB_USERNAME`
- `DOCKERHUB_TOKEN`

Changes limited to `README.md`, `helm/**` or `screenshots/**` do not trigger the workflow.

![GitHub Actions pipeline](screenshots/ci-github-actions.png)

## CD with Argo CD

```bash
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl patch svc argocd-server -n argocd -p '{"spec": {"type": "LoadBalancer"}}'
kubectl get svc -n argocd
```

Sign in as `admin` with the initial password:

```bash
kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath="{.data.password}" | base64 --decode
```

Change the password after the first login.

Create an application in the UI with these settings:

| Setting | Value |
|---|---|
| Repository | `https://github.com/Chamindu24/go-app-Devops.git` |
| Path | `helm/go-app-chart` |
| Cluster | `https://kubernetes.default.svc` |
| Namespace | `default` |
| Sync policy | Automatic |

If you already installed the release with Helm, run `helm uninstall go-app` first so only Argo CD manages it.

![Argo CD application](screenshots/argocd.png)

## Troubleshooting

Problems hit while building this project:

| Symptom | Cause | Fix |
|---|---|---|
| Image would not run on EKS nodes | ARM64 image, AMD64 nodes | Build with `--platform linux/amd64` |
| NodePort not reachable | `kube-proxy` missing | Install the `kube-proxy` add-on |
| `lookup argocd-repo-server ... i/o timeout` | CoreDNS missing | Install the `coredns` add-on |

```bash
aws eks create-addon --cluster-name go-app-cluster --addon-name kube-proxy --region us-east-1
aws eks create-addon --cluster-name go-app-cluster --addon-name coredns --region us-east-1
kubectl get daemonsets,deployments -n kube-system
```

The Terraform configuration now includes both add-ons.

## Clean up

Delete the Argo CD application in the UI (with cascade) first. Then remove the load balancers before destroying the infrastructure:

```bash
kubectl delete namespace argocd
kubectl delete -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.11.1/deploy/static/provider/aws/deploy.yaml
cd eks-terraform
terraform destroy
```

## What I learned

- Multi-stage Docker builds and CPU architecture compatibility
- Provisioning a VPC and EKS cluster with Terraform
- The roles of VPC CNI, kube-proxy and CoreDNS
- Exposing apps with Services and Ingress
- Packaging with Helm and delivering with GitOps

## Author

**Chamindu Sathsara** – [@Chamindu24](https://github.com/Chamindu24)

## License

Licensed under the [Apache License 2.0](LICENSE).