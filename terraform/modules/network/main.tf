resource "oci_core_vcn" "db" {
  compartment_id = var.compartment_ocid
  cidr_blocks    = ["10.45.0.0/16"]
  display_name   = "database-vcn"
  dns_label      = "dbvcn"
}

resource "oci_core_subnet" "private" {
  compartment_id             = var.compartment_ocid
  vcn_id                     = oci_core_vcn.db.id
  cidr_block                 = "10.45.1.0/24"
  display_name               = "database-private"
  dns_label                  = "private"
  prohibit_internet_ingress  = true
  prohibit_public_ip_on_vnic = true
}
