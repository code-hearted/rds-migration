locals {
  name       = var.project
  ssm_prefix = "/${var.project}"
  db_name    = "appdb"

  # Paths to files that live outside the Terraform folder.
  repo_root = "${path.root}/../.."

  tags = merge(
    {
      Project   = var.project
      ManagedBy = "terraform"
    },
    var.tags,
  )
}
