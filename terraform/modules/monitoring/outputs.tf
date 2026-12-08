output "topic_id" {
  value = oci_ons_notification_topic.alerts.id
}

output "test_surface" {
  value = {
    severity      = oci_monitoring_alarm.cpu_hot.severity
    namespace     = oci_monitoring_alarm.cpu_hot.namespace
    enabled       = oci_monitoring_alarm.cpu_hot.is_enabled
    dest_is_topic = oci_monitoring_alarm.cpu_hot.destinations[0] == oci_ons_notification_topic.alerts.id
  }
}
