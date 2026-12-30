# EKS autoscaling demo

Flask app in Docker on Amazon EKS, deployed with Helm and GitHub Actions, autoscaled by CPU,
monitored with Prometheus and Grafana, load tested with k6.

## Cost warning
EKS has no free tier for the control plane ($0.10/hour). With 3 t3.small nodes and public IPs,
expect roughly $0.19/hour (estimate), about $4.50/day. AWS credits can cover this.
**Run `./scripts/down.sh` after every session.**

## Before you start
1. Check your credit balance and set an AWS Budget alert.
2. Install: AWS CLI v2, eksctl, kubectl, Helm, Docker, openssl.
3. `aws configure` with an IAM identity allowed to create EKS, EC2, IAM, CloudFormation and ECR (not root).

## Run
    chmod +x scripts/*.sh
    ./scripts/up.sh          # about 20-30 minutes
    
    kubectl port-forward svc/web 8080:80          # http://localhost:8080
    kubectl -n monitoring port-forward svc/monitoring-grafana 3000:80

In Grafana (http://localhost:3000) open the "Web App" dashboard.

## Show autoscaling
    kubectl get hpa web -w      # terminal 1
    ./scripts/load.sh           # terminal 2

Pods should grow from 2 toward 6, then shrink several minutes after the load stops.

<img width="1446" height="370" alt="image" src="https://github.com/user-attachments/assets/cce6801a-2ea8-401e-9041-97c72bf1d291" />

<img width="1152" height="300" alt="image" src="https://github.com/user-attachments/assets/4a5c62c7-6033-4da3-ac39-12189fbc7c7a" />

## CI/CD
Push this folder to GitHub, run `./scripts/github-oidc.sh user/repo`, then add the
`AWS_ROLE_ARN` repository variable. Pushes to `main` build and roll out with no planned downtime.

## Clean up
    ./scripts/down.sh
The IAM role `eks-demo-deploy` costs nothing; delete it in IAM if you no longer need it.
