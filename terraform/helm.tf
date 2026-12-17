# -----------------------------------------------------------------------------
# Karpenter CRDs, Controller & Default NodePool/EC2NodeClass via Helm
# -----------------------------------------------------------------------------

resource "helm_release" "karpenter_crd" {
  name             = "karpenter-crd"
  repository       = "oci://public.ecr.aws/karpenter"
  chart            = "karpenter-crd"
  version          = var.karpenter_version
  namespace        = var.karpenter_namespace
  create_namespace = true
  wait             = true
}

resource "helm_release" "karpenter" {
  name             = "karpenter"
  repository       = "oci://public.ecr.aws/karpenter"
  chart            = "karpenter"
  version          = var.karpenter_version
  namespace        = var.karpenter_namespace
  create_namespace = true
  wait             = true
  timeout          = 600

  values = [yamlencode({
    replicas = var.karpenter_replicas
    serviceAccount = {
      annotations = {
        "eks.amazonaws.com/role-arn" = aws_iam_role.karpenter_controller.arn
      }
    }
    settings = {
      clusterName       = var.cluster_name
      clusterEndpoint   = local.cluster_endpoint
      interruptionQueue = aws_sqs_queue.karpenter_interruption.name
    }
  })]

  depends_on = [
    helm_release.karpenter_crd,
    aws_iam_role_policy_attachment.karpenter_controller_policies,
    aws_eks_access_entry.karpenter_node,
    aws_ec2_tag.private_subnet_karpenter_discovery,
    aws_ec2_tag.cluster_sg_karpenter_discovery,
  ]
}

resource "helm_release" "karpenter_nodepools" {
  name      = "karpenter-nodepools"
  chart     = "${path.module}/../charts/karpenter-nodepools"
  namespace = var.karpenter_namespace
  wait      = true

  values = [yamlencode({
    clusterName        = var.cluster_name
    nodeRoleName       = aws_iam_role.karpenter_node.name
    volumeSize         = "${var.node_volume_size_gb}Gi"
    cpuLimit           = var.nodepool_cpu_limit
    memoryLimit        = var.nodepool_memory_limit
    capacityTypes      = var.capacity_types
    instanceCategories = var.instance_categories
    consolidateAfter   = var.consolidate_after
  })]

  depends_on = [helm_release.karpenter]
}
