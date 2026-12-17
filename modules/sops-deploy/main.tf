terraform {
  required_providers {
    external = {
      source  = "hashicorp/external"
      version = "~> 2.3"
    }
  }
}

locals {
  dest_folder = dirname(var.dest)
}

resource "terraform_data" "deploy" {
  triggers_replace = concat([
    var.user,
    var.host,
    filesha256(var.path)
  ], var.triggers)

  connection {
    type = "ssh"
    user = var.user
    host = var.host
  }

  provisioner "remote-exec" {
    inline = [
      "[ -d ${local.dest_folder} ] || ${var.sudo ? "sudo " : ""}mkdir -p ${local.dest_folder}",
    ]
  }

  provisioner "local-exec" {
    command = <<-EOT
      [ -d ${path.module}/${self.id} ] || mkdir -p ${path.module}/${self.id}
      sops --extract '${var.key}' -d ${var.path} > ${path.module}/${self.id}/key.txt
    EOT
  }

  # With sudo, the key is staged in /tmp (user-writable) and moved into
  # place with sudo install (root-owned 0600); without it, upload directly.
  provisioner "file" {
    source      = "${path.module}/${self.id}/key.txt"
    destination = var.sudo ? "/tmp/sops-key-${self.id}" : var.dest
  }

  provisioner "remote-exec" {
    inline = var.sudo ? [
      "sudo install -m 600 -o root -g root /tmp/sops-key-${self.id} ${var.dest}",
      "rm -f /tmp/sops-key-${self.id}",
    ] : ["true"]
  }

  provisioner "local-exec" {
    command = "rm -rf ${path.module}/${self.id}"
  }
}