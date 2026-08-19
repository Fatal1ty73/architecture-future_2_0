vm_name            = "future20-prod-app"
zone               = "ru-central1-a"
platform_id        = "standard-v3"
cores              = 8
core_fraction      = 100
memory_gb          = 16
boot_disk_image_id = "fd806c8slu9j1pa87msc"
boot_disk_size_gb  = 50
data_disk_size_gb  = 100
subnet_id          = "e2p1a2b3c4d5e6f7g8h9"
assign_public_ip   = false
ssh_user           = "ubuntu"
ssh_public_key     = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIProdPlaceholderPublicKeyReplaceMe00000 prod@future20"

labels = {
  environment = "prod"
  project     = "future20-data-platform"
}
