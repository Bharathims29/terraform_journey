# IAM role used by the EC2 backend instance for SSM, deployments, and asset access.
module "ssm_iam_role" {
  source             = "./modules/iam"
  policy_name        = "ssm-policy-ec2-backend-server"
  policy_description = "Policy to allow EC2 backend access to required AWS services."
  custom_policy      = true

  # Custom permissions required by the backend application.
  policy_document = jsonencode({
    Version = "2012-10-17",
    Statement = [
      # Allows the instance to list configured asset buckets.
      {
        "Sid" : "AllowListObjects",
        "Effect" : "Allow",
        "Action" : "s3:ListBucket",
        "Resource" : [
          "arn:aws:s3:::${var.assets_bucket_name}/*",
          "arn:aws:s3:::${var.private_assets_bucket_name}/*",
        ]
      },
      # Allows the instance to read, upload, tag, and delete objects in asset buckets.
      {
        "Sid" : "AllowObjectActions",
        "Effect" : "Allow",
        "Action" : [
          "s3:DeleteObject",
          "s3:GetObject",
          "s3:GetObjectTagging",
          "s3:GetObjectAcl",
          "s3:PutObject",
          "s3:PutObjectAcl",
          "s3:PutObjectTagging",
          "s3:DeleteObjectTagging",
          "s3:ListBucket",
          "s3:Put*",
          "s3:Get*",
          "s3:List*"
        ],
        "Resource" : [
          "arn:aws:s3:::${var.assets_bucket_name}/*",
          "arn:aws:s3:::${var.private_assets_bucket_name}/*",
        ]
      },
      # Allows deployment and management actions for AWS Amplify.
      {
        "Sid" : "AmplifyPermissions",
        "Effect" : "Allow",
        "Action" : [
          "amplify:AssociateWebACL",
          "amplify:CreateDeployment",
          "amplify:UpdateWebHook",
          "amplify:UpdateDomainAssociation",
          "amplify:ListBackendEnvironments",
          "amplify:CreateBranch",
          "amplify:StartJob",
          "amplify:CreateDomainAssociation",
          "amplify:ListApps",
          "amplify:GenerateAccessLogs",
          "amplify:GetBranch",
          "amplify:GetWebHook",
          "amplify:GetDomainAssociation",
          "amplify:GetApp",
          "amplify:UpdateApp",
          "amplify:DeleteDomainAssociation",
          "amplify:GetJob",
          "amplify:GetArtifactUrl",
          "amplify:ListJobs",
          "amplify:ListDomainAssociations",
          "amplify:UpdateBranch",
          "amplify:GetBackendEnvironment",
          "amplify:ListWebHooks",
          "amplify:CreateWebHook",
          "amplify:ListBranches",
          "amplify:CreateBackendEnvironment",
          "amplify:GetWebACLForResource",
          "amplify:ListArtifacts",
          "amplify:StartDeployment",
          "amplify:ListResourcesForWebACL",
          "amplify:ListTagsForResource"
        ],
        "Resource" : "*"
      },
      # Allows read and tag operations for Route 53 DNS resources.
      {
        "Sid" : "Route53Permissions",
        "Effect" : "Allow",
        "Action" : [
          "route53:ListTrafficPolicyInstances",
          "route53:GetTrafficPolicyInstanceCount",
          "route53:GetChange",
          "route53:ListTrafficPolicyVersions",
          "route53:TestDNSAnswer",
          "route53:GetHostedZone",
          "route53:GetHealthCheck",
          "route53:ListHostedZonesByName",
          "route53:ListQueryLoggingConfigs",
          "route53:ListHostedZonesByVPC",
          "route53:GetCheckerIpRanges",
          "route53:ListTrafficPolicies",
          "route53:ListResourceRecordSets",
          "route53:ListGeoLocations",
          "route53:GetTrafficPolicyInstance",
          "route53:GetHostedZoneCount",
          "route53:GetDNSSEC",
          "route53:GetHealthCheckCount",
          "route53:GetQueryLoggingConfig",
          "route53:ListReusableDelegationSets",
          "route53:GetHealthCheckLastFailureReason",
          "route53:GetHealthCheckStatus",
          "route53:ListTrafficPolicyInstancesByHostedZone",
          "route53:ListHostedZones",
          "route53:ListVPCAssociationAuthorizations",
          "route53:GetReusableDelegationSetLimit",
          "route53:GetReusableDelegationSet",
          "route53:ListTagsForResource",
          "route53:ListTagsForResources",
          "route53:GetAccountLimit",
          "route53:ListTrafficPolicyInstancesByPolicy",
          "route53:ListCidrBlocks",
          "route53:ListHealthChecks",
          "route53:ChangeTagsForResource",
          "route53:GetGeoLocation",
          "route53:GetHostedZoneLimit",
          "route53:ListCidrCollections",
          "route53:ListCidrLocations",
          "route53:GetTrafficPolicy"
        ],
        "Resource" : "*"
      }

    ]
  })

  # AWS managed policies attached in addition to the custom policy above.
  managed_policy_arns = [
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore",
    "arn:aws:iam::aws:policy/service-role/AWSCodeDeployRole",
    "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess",
    "arn:aws:iam::aws:policy/AmazonSESFullAccess"
  ]

  role_name = "ssmandcodedeploy-ec2-backend-role"

  # Trust policy that allows EC2 instances to assume this role.
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Principal = {
          Service = "ec2.amazonaws.com"
        },
        Effect = "Allow",
        Sid    = ""
      }
    ]
  })

  # Instance profile is required to attach this role to EC2.
  create_instance_profile = true
  instance_profile_name   = "ssm-ec2-backend-profile"
  managed_policy          = true

}

output "ssm_policy_role_arn" {
  description = "ARN of the SSM IAM role for EC2."
  value       = module.ssm_iam_role.role_arn
}

output "ssm_policy_profile_name" {
  description = "Name of the SSM IAM instance profile."
  value       = module.ssm_iam_role.profile_name
}
