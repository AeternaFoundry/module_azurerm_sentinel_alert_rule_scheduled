variable "sentinel_alert_rule_scheduleds" {
  description = <<EOT
Map of sentinel_alert_rule_scheduleds, attributes below
Required:
    - display_name
    - log_analytics_workspace_id
    - name
    - query
    - severity
Optional:
    - alert_rule_template_guid
    - alert_rule_template_version
    - custom_details
    - description
    - enabled
    - query_frequency
    - query_period
    - suppression_duration
    - suppression_enabled
    - tactics
    - techniques
    - trigger_operator
    - trigger_threshold
    - alert_details_override (block):
        - description_format (optional)
        - display_name_format (optional)
        - dynamic_property (optional, block):
            - name (required)
            - value (required)
        - severity_column_name (optional)
        - tactics_column_name (optional)
    - entity_mapping (block):
        - entity_type (required)
        - field_mapping (required, block):
            - column_name (required)
            - identifier (required)
    - event_grouping (block):
        - aggregation_method (required)
    - incident (block):
        - create_incident_enabled (required)
        - grouping (required, block):
            - by_alert_details (optional)
            - by_custom_details (optional)
            - by_entities (optional)
            - enabled (optional)
            - entity_matching_method (optional)
            - lookback_duration (optional)
            - reopen_closed_incidents (optional)
    - sentinel_entity_mapping (block):
        - column_name (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    display_name                = string
    log_analytics_workspace_id  = string
    name                        = string
    query                       = string
    severity                    = string
    alert_rule_template_guid    = optional(string)
    alert_rule_template_version = optional(string)
    custom_details              = optional(map(string))
    description                 = optional(string)
    enabled                     = optional(bool)
    query_frequency             = optional(string)
    query_period                = optional(string)
    suppression_duration        = optional(string)
    suppression_enabled         = optional(bool)
    tactics                     = optional(set(string))
    techniques                  = optional(set(string))
    trigger_operator            = optional(string)
    trigger_threshold           = optional(number)
    alert_details_override = optional(list(object({
      description_format  = optional(string)
      display_name_format = optional(string)
      dynamic_property = optional(list(object({
        name  = string
        value = string
      })))
      severity_column_name = optional(string)
      tactics_column_name  = optional(string)
    })))
    entity_mapping = optional(list(object({
      entity_type = string
      field_mapping = list(object({
        column_name = string
        identifier  = string
      }))
    })))
    event_grouping = optional(object({
      aggregation_method = string
    }))
    incident = optional(object({
      create_incident_enabled = bool
      grouping = object({
        by_alert_details        = optional(list(string))
        by_custom_details       = optional(list(string))
        by_entities             = optional(list(string))
        enabled                 = optional(bool)
        entity_matching_method  = optional(string)
        lookback_duration       = optional(string)
        reopen_closed_incidents = optional(bool)
      })
    }))
    sentinel_entity_mapping = optional(list(object({
      column_name = string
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
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.entity_mapping == null || (length(v.entity_mapping) <= 10)
      )
    ])
    error_message = "Each entity_mapping list must contain at most 10 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.entity_mapping == null || alltrue([for item in v.entity_mapping : (length(item.field_mapping) >= 1 && length(item.field_mapping) <= 3)])
      )
    ])
    error_message = "Each field_mapping list must contain between 1 and 3 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.sentinel_entity_mapping == null || (length(v.sentinel_entity_mapping) <= 10)
      )
    ])
    error_message = "Each sentinel_entity_mapping list must contain at most 10 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        can(regex("^(/[^/]+/[^/]+)+$", v.log_analytics_workspace_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        length(v.display_name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.alert_rule_template_guid == null || (can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", v.alert_rule_template_guid)))
      )
    ])
    error_message = "must be a valid UUID"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.description == null || (length(v.description) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.event_grouping == null || (contains(["AlertPerResult", "SingleAlert"], v.event_grouping.aggregation_method))
      )
    ])
    error_message = "must be one of: \"AlertPerResult\", \"SingleAlert\""
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.tactics == null || (alltrue([for x in v.tactics : contains(["Collection", "CommandAndControl", "CredentialAccess", "DefenseEvasion", "Discovery", "Execution", "Exfiltration", "Impact", "ImpairProcessControl", "InhibitResponseFunction", "InitialAccess", "LateralMovement", "Persistence", "PreAttack", "PrivilegeEscalation", "Reconnaissance", "ResourceDevelopment"], x)]))
      )
    ])
    error_message = "must be one of: \"Collection\", \"CommandAndControl\", \"CredentialAccess\", \"DefenseEvasion\", \"Discovery\", \"Execution\", \"Exfiltration\", \"Impact\", \"ImpairProcessControl\", \"InhibitResponseFunction\", \"InitialAccess\", \"LateralMovement\", \"Persistence\", \"PreAttack\", \"PrivilegeEscalation\", \"Reconnaissance\", \"ResourceDevelopment\""
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.techniques == null || (alltrue([for x in v.techniques : length(x) > 0]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.incident == null || (v.incident.grouping.entity_matching_method == null || (contains(["AllEntities", "AnyAlert", "Selected"], v.incident.grouping.entity_matching_method)))
      )
    ])
    error_message = "must be one of: \"AllEntities\", \"AnyAlert\", \"Selected\""
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.incident == null || (v.incident.grouping.by_entities == null || (alltrue([for x in v.incident.grouping.by_entities : contains(["Account", "AzureResource", "CloudApplication", "DNS", "File", "FileHash", "Host", "IP", "MailCluster", "MailMessage", "Mailbox", "Malware", "Process", "RegistryKey", "RegistryValue", "SecurityGroup", "SubmissionMail", "URL"], x)])))
      )
    ])
    error_message = "must be one of: \"Account\", \"AzureResource\", \"CloudApplication\", \"DNS\", \"File\", \"FileHash\", \"Host\", \"IP\", \"MailCluster\", \"MailMessage\", \"Mailbox\", \"Malware\", \"Process\", \"RegistryKey\", \"RegistryValue\", \"SecurityGroup\", \"SubmissionMail\", \"URL\""
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.incident == null || (v.incident.grouping.by_alert_details == null || (alltrue([for x in v.incident.grouping.by_alert_details : contains(["DisplayName", "Severity"], x)])))
      )
    ])
    error_message = "must be one of: \"DisplayName\", \"Severity\""
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.incident == null || (v.incident.grouping.by_custom_details == null || (alltrue([for x in v.incident.grouping.by_custom_details : length(x) > 0])))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        contains(["High", "Informational", "Low", "Medium"], v.severity)
      )
    ])
    error_message = "must be one of: \"High\", \"Informational\", \"Low\", \"Medium\""
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        length(v.query) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.trigger_operator == null || (contains(["Equal", "GreaterThan", "LessThan", "NotEqual"], v.trigger_operator))
      )
    ])
    error_message = "must be one of: \"Equal\", \"GreaterThan\", \"LessThan\", \"NotEqual\""
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.trigger_threshold == null || (v.trigger_threshold >= 0)
      )
    ])
    error_message = "must be at least 0"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.alert_details_override == null || alltrue([for item in v.alert_details_override : (item.description_format == null || (length(item.description_format) > 0))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.alert_details_override == null || alltrue([for item in v.alert_details_override : (item.display_name_format == null || (length(item.display_name_format) > 0))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.alert_details_override == null || alltrue([for item in v.alert_details_override : (item.severity_column_name == null || (length(item.severity_column_name) > 0))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.alert_details_override == null || alltrue([for item in v.alert_details_override : (item.tactics_column_name == null || (length(item.tactics_column_name) > 0))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.alert_details_override == null || alltrue([for item in v.alert_details_override : (item.dynamic_property == null || alltrue([for item in item.dynamic_property : (contains(["AlertLink", "ConfidenceLevel", "ConfidenceScore", "ExtendedLinks", "ProductComponentName", "ProductName", "ProviderName", "RemediationSteps", "SubTechniques", "Techniques"], item.name))]))])
      )
    ])
    error_message = "must be one of: \"AlertLink\", \"ConfidenceLevel\", \"ConfidenceScore\", \"ExtendedLinks\", \"ProductComponentName\", \"ProductName\", \"ProviderName\", \"RemediationSteps\", \"SubTechniques\", \"Techniques\""
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.alert_details_override == null || alltrue([for item in v.alert_details_override : (item.dynamic_property == null || alltrue([for item in item.dynamic_property : (length(item.value) > 0)]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.custom_details == null || (alltrue([for x in v.custom_details : length(x) > 0]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.entity_mapping == null || alltrue([for item in v.entity_mapping : (contains(["Account", "AzureResource", "CloudApplication", "DNS", "File", "FileHash", "Host", "IP", "MailCluster", "MailMessage", "Mailbox", "Malware", "Process", "RegistryKey", "RegistryValue", "SecurityGroup", "SubmissionMail", "URL"], item.entity_type))])
      )
    ])
    error_message = "must be one of: \"Account\", \"AzureResource\", \"CloudApplication\", \"DNS\", \"File\", \"FileHash\", \"Host\", \"IP\", \"MailCluster\", \"MailMessage\", \"Mailbox\", \"Malware\", \"Process\", \"RegistryKey\", \"RegistryValue\", \"SecurityGroup\", \"SubmissionMail\", \"URL\""
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.entity_mapping == null || alltrue([for item in v.entity_mapping : (alltrue([for item in item.field_mapping : (length(item.identifier) > 0)]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.entity_mapping == null || alltrue([for item in v.entity_mapping : (alltrue([for item in item.field_mapping : (length(item.column_name) > 0)]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.sentinel_alert_rule_scheduleds : (
        v.sentinel_entity_mapping == null || alltrue([for item in v.sentinel_entity_mapping : (length(item.column_name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 5 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

