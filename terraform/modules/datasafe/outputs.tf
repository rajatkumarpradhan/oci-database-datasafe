output "target_id" {
  value = oci_data_safe_target_database.app.id
}

output "test_surface" {
  value = {
    connection_type = one([for c in oci_data_safe_target_database.app.connection_option : c.connection_type])
    db_type         = one([for d in oci_data_safe_target_database.app.database_details : d.database_type])
    user            = one([for c in oci_data_safe_target_database.app.credentials : c.user_name])
  }
}
