packer {
  required_plugins {
    googlecompute = {
      source  = "github.com/hashicorp/googlecompute"
      version = "~> 1"
    }
    ansible = {
      source  = "github.com/hashicorp/ansible"
      version = "~> 1"
    }
  }
}

source "googlecompute" "ubuntu" {
  project_id              = "gke-shruti"
  zone                    = "us-central1-a"
  machine_type            = "e2-micro"
  image_name              = "packer-ubuntu-gcp-{{timestamp}}"
  image_family            = "packer-ubuntu"
  source_image_family     = "ubuntu-2204-lts"
  source_image_project_id = ["ubuntu-os-cloud"]

  credentials_file = "packer-sa-key.json"
  ssh_username = "ubuntu"
}

build {
  sources = [
    "source.googlecompute.ubuntu"
  ]

  provisioner "ansible" {
    playbook_file = "ansible/playbook.yml"
    use_proxy = false
    user          = "ubuntu"
  }

  provisioner "shell" {
    inline = [
      "sudo apt-get update",
      "sudo apt-get install -y python3 python3-pip",
      "pip3 install flask requests"
    ]
  }
}
