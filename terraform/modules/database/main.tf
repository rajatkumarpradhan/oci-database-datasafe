resource "oci_database_autonomous_database" "app" {
  compartment_id              = var.compartment_ocid
  db_name                     = "appdb"
  display_name                = "appdb"
  db_workload                 = "OLTP"
  compute_model               = "ECPU"
  compute_count               = 2
  data_storage_size_in_gb     = 20
  is_free_tier                = true
  is_auto_scaling_enabled     = false
  license_model               = "LICENSE_INCLUDED"
  admin_password              = var.admin_password
  subnet_id                   = var.subnet_id
  is_mtls_connection_required = true

  freeform_tags = {
    project = "oci-database-datasafe"
  }
}
