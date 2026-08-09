variable "policy_name" {
  description = "IAM policy name."
  type        = string
  default     = "custom-policy"
}

variable "policy_description" {
  description = "IAM policy description."
  type        = string
  default     = "Custom policy description"
}

variable "policy_document" {
  description = "JSON document that defines the custom policy permissions."
  type        = string
  default     = "{}"
}

variable "role_name" {
  description = "IAM role name."
  type        = string
}

variable "assume_role_policy" {
  description = "Assume role policy document."
  type        = string
}

variable "managed_policy_arns" {
  description = "Managed policy ARNs to attach to the role."
  type        = list(string)
  default     = []
}

variable "create_instance_profile" {
  description = "Whether to create an instance profile for the IAM role."
  type        = bool
  default     = false
}

variable "instance_profile_name" {
  description = "IAM instance profile name."
  type        = string
  default     = null
}

variable "custom_policy" {
  description = "Whether to create and attach a custom policy to the IAM role."
  type        = bool
  default     = false
}

variable "managed_policy" {
  description = "Whether to attach managed policies to the IAM role."
  type        = bool
  default     = false
}
