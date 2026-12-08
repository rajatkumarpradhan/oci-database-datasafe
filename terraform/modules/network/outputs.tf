output "vcn_id" {
  value = oci_core_vcn.db.id
}

output "subnet_id" {
  value = oci_core_subnet.private.id
}

output "test_surface" {
  value = {
    private_subnet = oci_core_subnet.private.prohibit_internet_ingress
  }
}
