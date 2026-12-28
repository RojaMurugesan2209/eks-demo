#!/usr/bin/env bash
# usage: ./scripts/github-oidc.sh your-user/your-repo
set -euo pipefail
GH=${1:?owner/repo required}
REGION=ap-south-1
ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
ARN=arn:aws:iam::$ACCOUNT:role/eks-demo-deploy
PROVIDER=arn:aws:iam::$ACCOUNT:oidc-provider/token.actions.githubusercontent.com

aws iam get-open-id-connect-provider --open-id-connect-provider-arn $PROVIDER >/dev/null 2>&1 ||
  aws iam create-open-id-connect-provider --url https://token.actions.githubusercontent.com \
    --client-id-list sts.amazonaws.com >/dev/null

aws iam get-role --role-name eks-demo-deploy >/dev/null 2>&1 ||
aws iam create-role --role-name eks-demo-deploy --assume-role-policy-document "{
 \"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",
 \"Principal\":{\"Federated\":\"$PROVIDER\"},\"Action\":\"sts:AssumeRoleWithWebIdentity\",
 \"Condition\":{\"StringEquals\":{
  \"token.actions.githubusercontent.com:aud\":\"sts.amazonaws.com\",
  \"token.actions.githubusercontent.com:sub\":\"repo:$GH:ref:refs/heads/main\"}}}]}" >/dev/null

aws iam put-role-policy --role-name eks-demo-deploy --policy-name deploy --policy-document "{
 \"Version\":\"2012-10-17\",\"Statement\":[
 {\"Effect\":\"Allow\",\"Action\":\"ecr:GetAuthorizationToken\",\"Resource\":\"*\"},
 {\"Effect\":\"Allow\",\"Action\":[\"ecr:BatchCheckLayerAvailability\",\"ecr:BatchGetImage\",\"ecr:InitiateLayerUpload\",\"ecr:UploadLayerPart\",\"ecr:CompleteLayerUpload\",\"ecr:PutImage\"],\"Resource\":\"arn:aws:ecr:$REGION:$ACCOUNT:repository/eks-demo\"},
 {\"Effect\":\"Allow\",\"Action\":\"eks:DescribeCluster\",\"Resource\":\"arn:aws:eks:$REGION:$ACCOUNT:cluster/eks-demo\"}]}"

# run after every cluster re-creation
aws eks create-access-entry --cluster-name eks-demo --region $REGION --principal-arn $ARN >/dev/null
aws eks associate-access-policy --cluster-name eks-demo --region $REGION --principal-arn $ARN \
  --access-scope type=cluster \
  --policy-arn arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy >/dev/null
echo "Add GitHub repo variable AWS_ROLE_ARN=$ARN"
