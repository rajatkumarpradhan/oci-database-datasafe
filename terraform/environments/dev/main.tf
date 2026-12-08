module "network" {
  source           = "../../modules/network"
  compartment_ocid = var.compartment_ocid
}

module "database" {
  source           = "../../modules/database"
  compartment_ocid = var.compartment_ocid
  subnet_id        = module.network.subnet_id
  admin_password   = var.admin_password
}

module "datasafe" {
  source           = "../../modules/datasafe"
  compartment_ocid = var.compartment_ocid
  vcn_id           = module.network.vcn_id
  subnet_id        = module.network.subnet_id
  adb_id           = module.database.adb_id
  admin_password   = var.admin_password
}

module "monitoring" {
  source           = "../../modules/monitoring"
  compartment_ocid = var.compartment_ocid
  alarm_email      = var.alarm_email
  adb_id           = module.database.adb_id
}
