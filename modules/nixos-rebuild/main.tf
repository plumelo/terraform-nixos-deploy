terraform {
  required_providers {
    external = {
      source  = "hashicorp/external"
      version = "~> 2.3"
    }
  }
}

locals {
  ssh_opts = join(" ", compact([
    var.forward_agent ? "-A" : "",
    var.identity_agent ? "$${SSH_AUTH_SOCK:+-o IdentityAgent=$SSH_AUTH_SOCK}" : "",
    "-o StrictHostKeyChecking=no",
    "-o UserKnownHostsFile=/dev/null",
  ]))
  build_host_flag = var.build_on_target ? " --build-host ${var.target_user}@${var.target_host}" : ""
}

resource "terraform_data" "nixos_rebuild" {
  triggers_replace = var.triggers

  provisioner "local-exec" {
    command = <<-EOT
      NIX_SSHOPTS="${local.ssh_opts}" \
        nixos-rebuild switch --no-reexec --flake ${var.attribute} --target-host ${var.target_user}@${var.target_host}${local.build_host_flag}${var.sudo ? " --sudo" : ""}
    EOT
  }
}