mock_provider "oci" {}

variables {
  region           = "ap-mumbai-1"
  tenancy_ocid     = "ocid1.tenancy.oc1..tftest"
  compartment_ocid = "ocid1.compartment.oc1..tftest"
  alarm_email      = "tftest@example.com"
  admin_password   = "tftest-NotAReal-Password-123"
}

run "free_tier_shape" {
  command = plan
  assert {
    condition     = module.database.test_surface.free_tier && tonumber(module.database.test_surface.ecpus) <= 2 && tonumber(module.database.test_surface.storage_gb) == 20
    error_message = "database must stay on the free-tier 2 ECPU / 20 GB shape"
  }
}

run "oltp_no_autoscaling" {
  command = plan
  assert {
    condition     = module.database.test_surface.workload == "OLTP" && module.database.test_surface.auto_scaling == false
    error_message = "workload must be OLTP with auto scaling off in dev"
  }
}

run "mtls_required" {
  command = plan
  assert {
    condition     = module.database.test_surface.mtls
    error_message = "mTLS must be required for database connections"
  }
}

run "private_subnet" {
  command = plan
  assert {
    condition     = module.network.test_surface.private_subnet
    error_message = "database subnet must block internet ingress"
  }
}

run "datasafe_registered_private" {
  command = plan
  assert {
    condition     = module.datasafe.test_surface.db_type == "AUTONOMOUS_DATABASE" && module.datasafe.test_surface.connection_type == "PRIVATE_ENDPOINT"
    error_message = "Data Safe target must register the ADB over a private endpoint"
  }
  assert {
    condition     = module.datasafe.test_surface.user == "ADMIN"
    error_message = "Data Safe must connect as ADMIN"
  }
}

run "alarm_wired" {
  command = apply
  assert {
    condition     = module.monitoring.test_surface.severity == "CRITICAL" && module.monitoring.test_surface.namespace == "oci_autonomous_database" && module.monitoring.test_surface.enabled
    error_message = "alarm must be CRITICAL on oci_autonomous_database and enabled"
  }
  assert {
    condition     = module.monitoring.test_surface.dest_is_topic
    error_message = "alarm destination must be the ONS topic"
  }
}
