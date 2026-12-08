output "adb_id" {
  value = module.database.adb_id
}

output "datasafe_target_id" {
  value = module.datasafe.target_id
}

output "alerts_topic_id" {
  value = module.monitoring.topic_id
}
