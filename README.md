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
<img width="1871" height="926" alt="image" src="https://github.com/user-attachments/assets/39aeb1bd-8c00-4cb9-b211-991f24eb4665" />
<img width="1832" height="830" alt="image" src="https://github.com/user-attachments/assets/fc976121-0051-47e0-9bde-caa0190b89b9" />
<img width="1888" height="911" alt="image" src="https://github.com/user-attachments/assets/7cb195e3-fae0-4a67-ac87-e1d2a6b34c89" />
<img width="1890" height="965" alt="image" src="https://github.com/user-attachments/assets/20d8e21d-0c07-41bf-ac16-2157299bc826" />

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
