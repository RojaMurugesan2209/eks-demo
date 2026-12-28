#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
eksctl delete cluster -f infra/cluster.yaml --wait
aws ecr delete-repository --repository-name eks-demo --region ap-south-1 --force
echo "Now check EC2, EBS volumes and CloudFormation in ap-south-1 for leftovers."
