#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
REGION=ap-south-1
ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
REPO=$ACCOUNT.dkr.ecr.$REGION.amazonaws.com/eks-demo
TAG=v1

eksctl create cluster -f infra/cluster.yaml

aws ecr describe-repositories --repository-names eks-demo --region $REGION >/dev/null 2>&1 ||
  aws ecr create-repository --repository-name eks-demo --region $REGION >/dev/null
aws ecr get-login-password --region $REGION |
  docker login -u AWS --password-stdin "${REPO%/*}"
docker build --platform linux/amd64 -t $REPO:$TAG app
docker push $REPO:$TAG

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
PASS=$(openssl rand -hex 12)
helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  -n monitoring --create-namespace -f infra/monitoring.yaml \
  --set grafana.adminPassword="$PASS" --wait --timeout 10m
kubectl apply -f infra/dashboard.json
helm upgrade --install web chart --set image.repository=$REPO --set image.tag=$TAG --wait

echo "Grafana user: admin  password: $PASS"
echo "Run: kubectl -n monitoring port-forward svc/monitoring-grafana 3000:80"
