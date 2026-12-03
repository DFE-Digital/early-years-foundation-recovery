variable "environment" {
  description = "Environment to deploy resources"
  type        = string
}

variable "location" {
  description = "Name of the Azure region to deploy resources"
  type        = string
}

variable "resource_group" {
  description = "Name of the Azure Resource Group to deploy resources"
  type        = string
}

variable "resource_name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "logs_id" {
  description = "ID of the Log Analytics workspace for Key Vault diagnostics"
  type        = string
}

variable "key_vault_alert_email" {
  description = "Email address for Key Vault security alerts"
  type        = string
}

variable "domain_name_label" {
  description = "DNS name label for assignment to Application Gateway"
  type        = string
}

variable "kv_certificate_authority_label" {
  description = "Label for the Certificate Authority"
  type        = string
}

variable "kv_certificate_authority_name" {
  description = "Name of the Certificate Authority"
  type        = string
}

variable "kv_certificate_authority_username" {
  description = "Username for the Certificate provider"
  type        = string
}

variable "kv_certificate_authority_password" {
  description = "Password the Certificate provider"
  type        = string
}

variable "kv_certificate_authority_admin_email" {
  description = "Email Address of the Certificate Authority Admin"
  type        = string
}

variable "kv_certificate_authority_admin_first_name" {
  description = "First Name of the Certificate Authority Admin"
  type        = string
}

variable "kv_certificate_authority_admin_last_name" {
  description = "Last Name of the Certificate Authority Admin"
  type        = string
}

variable "kv_certificate_authority_admin_phone_no" {
  description = "Phone No. of the Certificate Authority Admin"
  type        = string
}

variable "kv_certificate_label" {
  description = "Label for the Certificate"
  type        = string
}

variable "kv_certificate_subject" {
  description = "Subject of the Certificate"
  type        = string
}

variable "as_service_principal_object_id" {
  description = "Object ID of the App Service platform service principal"
  type        = string
  sensitive   = true
}


# Key Vault role assignments are deferred until the principals are available.
# variable "kv_officer_object_id" {
#   description = "Object ID of the principal assigned the Key Vault Certificates Officer role"
#   type        = string
# }

# variable "kv_administrator_object_id" {
#   description = "Object ID of the principal assigned the Key Vault Administrator role"
#   type        = string
# }

# variable "kv_admin_sp_object_id" {
#   description = "Object ID of the service principal assigned the Key Vault Administrator role"
#   type        = string
# }

# variable "kv_user_object_id" {
#   description = "Object ID of the principal assigned the Key Vault user role"
#   type        = string
# }