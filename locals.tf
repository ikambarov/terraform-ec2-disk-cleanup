locals {
  name = var.project_name

  common_tags = merge(
    {
      Project   = var.project_name
      ManagedBy = "Terraform"
    },
    var.tags
  )

  ec2_tags = merge(
    local.common_tags,
    {
      (var.required_tag_key) = var.required_tag_value
      Name                   = "${local.name}-target"
    }
  )

  lambda_function_name = "${local.name}-lambda"
  lambda_log_group     = "/aws/lambda/${local.lambda_function_name}"
  lambda_zip_file      = startswith(var.lambda_zip_path, "/") ? var.lambda_zip_path : "${path.module}/${var.lambda_zip_path}"

  selected_default_subnet_azs = slice(sort(data.aws_ec2_instance_type_offerings.selected.locations), 0, 3)
  default_subnet_ids          = sort(data.aws_subnets.default.ids)
  default_subnet_id           = local.default_subnet_ids[0]

  target_instance_arn = "arn:${data.aws_partition.current.partition}:ec2:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:instance/${aws_instance.cleanup_target.id}"
  ssm_document_arn    = "arn:${data.aws_partition.current.partition}:ssm:${data.aws_region.current.region}:*:document/${var.ssm_document_name}"
}
