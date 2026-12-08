output "adb_id" {
  value = oci_database_autonomous_database.app.id
}

output "test_surface" {
  value = {
    workload     = oci_database_autonomous_database.app.db_workload
    ecpus        = oci_database_autonomous_database.app.compute_count
    storage_gb   = oci_database_autonomous_database.app.data_storage_size_in_gb
    free_tier    = oci_database_autonomous_database.app.is_free_tier
    auto_scaling = oci_database_autonomous_database.app.is_auto_scaling_enabled
    mtls         = oci_database_autonomous_database.app.is_mtls_connection_required
  }
}
