data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

data "aws_eks_cluster" "this" {
  name = var.cluster_name
}

data "aws_ssm_parameter" "cluster_info" {
  count = var.use_ssm_discovery ? 1 : 0
  name  = var.ssm_cluster_info_parameter
}

data "aws_iam_openid_connect_provider" "eks" {
  url = data.aws_eks_cluster.this.identity[0].oidc[0].issuer
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_eks_cluster.this.vpc_config[0].vpc_id]
  }

  filter {
    name   = "tag:kubernetes.io/role/internal-elb"
    values = ["1"]
  }
}

locals {
  account_id = data.aws_caller_identity.current.account_id
  partition  = data.aws_partition.current.partition
  dns_suffix = data.aws_partition.current.dns_suffix

  ssm_info = var.use_ssm_discovery ? jsondecode(data.aws_ssm_parameter.cluster_info[0].value) : {}

  cluster_endpoint          = data.aws_eks_cluster.this.endpoint
  cluster_security_group_id = data.aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
  oidc_provider_arn         = data.aws_iam_openid_connect_provider.eks.arn
  oidc_issuer_hostpath      = replace(data.aws_eks_cluster.this.identity[0].oidc[0].issuer, "https://", "")
  private_subnet_ids        = var.use_ssm_discovery ? tolist(local.ssm_info.private_subnet_ids) : sort(data.aws_subnets.private.ids)
}
