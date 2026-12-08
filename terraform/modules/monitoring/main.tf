resource "oci_ons_notification_topic" "alerts" {
  compartment_id = var.compartment_ocid
  name           = "database-alerts"
}

resource "oci_ons_subscription" "email" {
  compartment_id = var.compartment_ocid
  topic_id       = oci_ons_notification_topic.alerts.id
  protocol       = "EMAIL"
  endpoint       = var.alarm_email
}

resource "oci_monitoring_alarm" "cpu_hot" {
  compartment_id        = var.compartment_ocid
  display_name          = "adb-cpu-hot"
  destinations          = [oci_ons_notification_topic.alerts.id]
  is_enabled            = true
  metric_compartment_id = var.compartment_ocid
  namespace             = "oci_autonomous_database"
  query                 = "CpuUtilization[5m]{resourceId = \"${var.adb_id}\"}.groupingFunction().max() > 90"
  severity              = "CRITICAL"
  message_format        = "ONS_OPTIMIZED"

  freeform_tags = {
    project = "oci-database-datasafe"
  }
}
