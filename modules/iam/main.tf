resource "aws_iam_role" "iam_role" {
  name               = var.role_name
  assume_role_policy = var.assume_role_policy
}

resource "aws_iam_policy" "iam_policy" {
  count       = var.custom_policy ? 1 : 0
  name        = var.policy_name
  description = var.policy_description
  policy      = var.policy_document
}

resource "aws_iam_role_policy_attachment" "custom_policy_attach" {
  count      = var.custom_policy ? 1 : 0
  role       = aws_iam_role.iam_role.name
  policy_arn = aws_iam_policy.iam_policy[count.index].arn
}

resource "aws_iam_role_policy_attachment" "managed_policy_attach" {
  count      = var.managed_policy ? length(var.managed_policy_arns) : 0
  role       = aws_iam_role.iam_role.name
  policy_arn = var.managed_policy_arns[count.index]
}

resource "aws_iam_instance_profile" "profile_name" {
  count = var.create_instance_profile ? 1 : 0
  name  = var.instance_profile_name
  role  = aws_iam_role.iam_role.name
}
