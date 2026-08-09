output "role_arn" {
  description = "The Amazon Resource Name (ARN) of the created IAM role."
  value       = aws_iam_role.iam_role.arn
}

output "policy_arn" {
  description = "The Amazon Resource Name (ARN) of the custom IAM policy, if `var.custom_policy` is true. Otherwise, this output will be null."
  value       = var.custom_policy ? aws_iam_policy.iam_policy[0].arn : null
}

output "profile_name" {
  description = "The name of the IAM instance profile, if `var.create_instance_profile` is true. Otherwise, this output will be null."
  value       = var.create_instance_profile ? aws_iam_instance_profile.profile_name[0].name : null
}
