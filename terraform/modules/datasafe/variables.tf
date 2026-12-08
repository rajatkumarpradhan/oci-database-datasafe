variable "compartment_ocid" {
  type = string
}

variable "vcn_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "adb_id" {
  type = string
}

variable "admin_password" {
  type      = string
  sensitive = true
}
