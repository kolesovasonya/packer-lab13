packer {
  required_plugins {
    yandex = {
      source  = "github.com/hashicorp/yandex"
      version = "= 1.1.3"
    }
    ansible = {
      source  = "github.com/hashicorp/ansible"
      version = "= 1.1.6"
    }
  }
}

variable "folder_id" { type = string }
variable "subnet_id" { type = string }
variable "security_group_id" { type = string }
variable "zone" { type = string }

source "yandex" "flask" {
  folder_id                 = var.folder_id
  subnet_id                 = var.subnet_id
  security_group_ids        = [var.security_group_id]
  zone                      = var.zone
  use_ipv4_nat              = true
  source_image_family       = "ubuntu-2404-lts"
  ssh_username              = "ubuntu"
  ssh_clear_authorized_keys = true

  platform_id            = "standard-v3"
  instance_cores         = 2
  instance_core_fraction = 20
  instance_mem_gb        = 2
  disk_type              = "network-hdd"
  disk_size_gb           = 10
  instance_name          = "pr13-pmi-kolesova-build"
  image_name             = "pr13-pmi-kolesova-${formatdate("YYYYMMDDhhmmss", timestamp())}"
  image_labels           = { lab = "pr13-pmi-kolesova" }
}

build {
  sources = ["source.yandex.flask"]

  provisioner "ansible" {
    playbook_file = "build.yml"
    user          = "ubuntu"
  }

  post-processor "manifest" {
    output = "manifest.json"
  }
}
