resource "oci_data_safe_data_safe_private_endpoint" "db" {
  compartment_id = var.compartment_ocid
  display_name   = "datasafe-db-endpoint"
  vcn_id         = var.vcn_id
  subnet_id      = var.subnet_id
}

resource "oci_data_safe_target_database" "app" {
  compartment_id = var.compartment_ocid
  display_name   = "appdb-target"

  database_details {
    database_type          = "AUTONOMOUS_DATABASE"
    infrastructure_type    = "ORACLE_CLOUD"
    autonomous_database_id = var.adb_id
  }

  connection_option {
    connection_type              = "PRIVATE_ENDPOINT"
    datasafe_private_endpoint_id = oci_data_safe_data_safe_private_endpoint.db.id
  }

  credentials {
    user_name = "ADMIN"
    password  = var.admin_password
  }

  freeform_tags = {
    project = "oci-database-datasafe"
  }
}
