vm_name            = "future20-dev-app"
zone               = "ru-central1-d"
platform_id        = "standard-v3"
cores              = 2
core_fraction      = 20
memory_gb          = 4
boot_disk_image_id = "fd806c8slu9j1pa87msc"
boot_disk_size_gb  = 20
data_disk_size_gb  = 20
subnet_id          = "fl87q1lnprvdlnb7fsfm"
security_group_ids = ["enpf7cokggina0lur318"]
assign_public_ip   = true
ssh_user           = "ubuntu"
ssh_public_key     = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFrokCiwxJq/bZ+aP0jLtbXJfQeHKJB+woaMnkUm9V86 emil@MacStudio-Emil.local"

labels = {
  environment = "dev"
  project     = "future20-data-platform"
}
