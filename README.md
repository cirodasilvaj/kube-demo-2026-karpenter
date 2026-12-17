# EKS Node Autoscaling with Karpenter (`kube-demo-2026-karpenter`)

[![Terraform](https://img.shields.io/badge/Terraform-1.5+-623CE4.svg?logo=terraform)](https://www.terraform.io/)
[![Karpenter](https://img.shields.io/badge/Karpenter-v1.15.5-00A86B.svg?logo=kubernetes)](https://karpenter.sh/)
[![AWS EKS](https://img.shields.io/badge/AWS-EKS%201.30--1.36-FF9900.svg?logo=amazon-aws)](https://aws.amazon.com/eks/)

Non-intrusive **Karpenter** node autoscaling extension for the **`kube-demo-eks`** cluster provisioned by [`cirobessa/kube-demo-2026`](https://github.com/cirobessa/kube-demo-2026).

> **Zero-touch guarantee:** `kube-demo-2026` is not modified in any way. This repository discovers the existing cluster, OIDC provider, private subnets, and cluster security group dynamically via AWS EKS data sources and SSM Parameter Store (`/kube-demo-2026/cluster/info`), and stores its own Terraform state under `karpenter/terraform.tfstate`.

---

## Architecture

```mermaid
flowchart LR
    subgraph Base["Tier 1a: cirobessa/kube-demo-2026 (untouched)"]
        EKS["EKS Cluster (kube-demo-eks)\nManaged NodeGroup (t3.medium)"]
        SSM["SSM /kube-demo-2026/cluster/info\nOIDC + Private Subnets"]
    end

    subgraph Karpenter["Tier 1b: cirodasilvaj/kube-demo-2026-karpenter"]
        IRSA["KarpenterControllerRole (IRSA)\n& KarpenterNodeRole + AccessEntry"]
        SQS["SQS Interruption Queue\n+ 5 EventBridge Rules"]
        HELM["Karpenter v1.15.5 (Helm OCI)\n+ EC2NodeClass & NodePool"]
        EC2["Dynamic Spot / On-Demand Nodes\n(AL2023, c/m/r/t, auto-consolidated)"]
    end

    SSM -->|read-only discovery| HELM
    EKS -->|runs controller pods| HELM
    IRSA --> HELM
    SQS --> HELM
    HELM -->|provisions & consolidates| EC2
```

## What This Repo Provisions

- **Discovery Tags (`terraform/discovery.tf`)**: Adds `karpenter.sh/discovery = kube-demo-eks` to the existing private subnets and cluster security group without altering `kube-demo-2026` state.
- **IAM & EKS Access (`terraform/iam.tf`)**:
  - `KarpenterNodeRole-kube-demo-eks` + `aws_eks_access_entry` (`EC2_LINUX`) so newly provisioned nodes join the `API`-mode EKS cluster automatically.
  - `KarpenterControllerRole-kube-demo-eks` (IRSA) with least-privilege policies aligned with Karpenter `v1.15.5`.
- **Interruption Handling (`terraform/sqs.tf`)**: SQS queue + 5 EventBridge rules (Spot interruption, Rebalance recommendation, AWS Health, EC2 state-change, Capacity Reservation).
- **Karpenter Controller & NodePools (`terraform/helm.tf`, `charts/karpenter-nodepools/`)**:
  - Installs `karpenter-crd` and `karpenter` (`v1.15.5` from `oci://public.ecr.aws/karpenter`) in namespace `karpenter`.
  - Deploys `EC2NodeClass` (`default`, `al2023@latest`, encrypted 30Gi `gp3`, IMDSv2 required) and `NodePool` (`general-purpose`, `spot` + `on-demand`, families `c/m/r/t`, `WhenEmptyOrUnderutilized` consolidation after `30s`, capped at `32` vCPU / `64Gi` RAM).
- **Autoscaling Demos (`k8s/demo/`, `scripts/`)**:
  - `k8s/demo/inflate-deployment.yaml` + `scripts/test-autoscale.sh` to verify scale-out and consolidation.
  - `k8s/demo/hpa-demo.yaml` for Pod + Node autoscaling with `HorizontalPodAutoscaler`.

---

## Quick Start

### 1. Deploy via Script (after `kube-demo-2026` is up)

```bash
chmod +x scripts/deploy.sh scripts/test-autoscale.sh
./scripts/deploy.sh apply
```

### 2. Deploy via GitHub Actions

Configure the same repository secrets used in `kube-demo-2026` (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`, `AWS_REGION`) and push to `main` or trigger **Actions -> `karpenter` -> Run workflow**.

### 3. Test Node Autoscaling

```bash
./scripts/test-autoscale.sh 6
```

Watch Karpenter provision Spot/On-Demand nodes for the pending pods, and then consolidate them back down when scaled to `0`.
