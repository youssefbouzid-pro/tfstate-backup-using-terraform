locals {
  name_prefix = "${var.project}-${var.environment}-${var.owner}"

  common_tags = merge(
    {
      Project     = var.project
      Environment = var.environment
      Owner       = var.owner
      ManagedBy   = "Terraform"
    },
    var.tags,
  )
}
