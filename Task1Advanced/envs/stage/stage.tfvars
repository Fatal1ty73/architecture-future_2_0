vm_name            = "future20-stage-app"
zone               = "ru-central1-a"
platform_id        = "standard-v3"
cores              = 4
core_fraction      = 50
memory_gb          = 8
boot_disk_image_id = "fd806c8slu9j1pa87msc"
boot_disk_size_gb  = 30
data_disk_size_gb  = 50
subnet_id          = "e2s1a2b3c4d5e6f7g8h9"
assign_public_ip   = false
ssh_user           = "ubuntu"
ssh_public_key     = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIStagePlaceholderPublicKeyReplaceMe000000 stage@future20"

labels = {
  environment = "stage"
  project     = "future20-data-platform"
}
