variable "elastic_san_volume_groups" {
  description = <<EOT
Map of elastic_san_volume_groups, attributes below
Required:
    - elastic_san_id
    - name
Optional:
    - encryption_type
    - protocol_type
    - encryption (block):
        - key_vault_key_id (required)
        - user_assigned_identity_id (optional)
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - network_rule (block):
        - action (optional)
        - subnet_id (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    elastic_san_id  = string
    name            = string
    encryption_type = optional(string)
    protocol_type   = optional(string)
    encryption = optional(object({
      key_vault_key_id          = string
      user_assigned_identity_id = optional(string)
    }))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    network_rule = optional(list(object({
      action    = optional(string)
      subnet_id = string
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.elastic_san_volume_groups : (
        can(regex("^[a-z0-9][a-z0-9_-]{1,61}[a-z0-9]$", v.name))
      )
    ])
    error_message = "[from validate.ElasticSanVolumeGroupName: must match ^[a-z0-9][a-z0-9_-]{1,61}[a-z0-9]$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_san_volume_groups : (
        !can(regex("^[a-z0-9][a-z0-9_-]{1,61}[a-z0-9]$", v.name))
      )
    ])
    error_message = "[from validate.ElasticSanVolumeGroupName: must not match ^[a-z0-9][a-z0-9_-]{1,61}[a-z0-9]$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_san_volume_groups : (
        v.encryption_type == null || (contains(["EncryptionAtRestWithCustomerManagedKey", "EncryptionAtRestWithPlatformKey"], v.encryption_type))
      )
    ])
    error_message = "must be one of: \"EncryptionAtRestWithCustomerManagedKey\", \"EncryptionAtRestWithPlatformKey\""
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_san_volume_groups : (
        v.encryption == null || (v.encryption.user_assigned_identity_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.encryption.user_assigned_identity_id))))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_san_volume_groups : (
        v.network_rule == null || alltrue([for item in v.network_rule : (can(regex("^(/[^/]+/[^/]+)+$", item.subnet_id)))])
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_san_volume_groups : (
        v.network_rule == null || alltrue([for item in v.network_rule : (item.action == null || (contains(["Allow"], item.action)))])
      )
    ])
    error_message = "must be one of: \"Allow\""
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_san_volume_groups : (
        v.protocol_type == null || (contains(["Iscsi"], v.protocol_type))
      )
    ])
    error_message = "must be one of: \"Iscsi\""
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_san_volume_groups : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_san_volume_groups : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  # Note: 5 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

