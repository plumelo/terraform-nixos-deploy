# nixos-deploy

All-in-one module that combines `nix-drv`, `nixos-rebuild`, and optionally `sops-deploy` into a single convenient module.

Unlike typical NixOS Terraform modules that build on every `terraform apply`, nixtf evaluates the derivation at plan time via `nix-drv`. The build and deploy only fire when the derivation hash actually changes — so `terraform plan` tells you which hosts need a rebuild, and `terraform apply` only rebuilds what changed.

By default the closure is built locally and copied to the target. Set `build_on_target = true` to build on the target host instead (`--build-host target_user@target_host`). The target must have Nix with flakes enabled and access to fetch its inputs.

## Example Usage

**With sops:**

```hcl
module "deploy" {
  source          = "plumelo/deploy/nixos//modules/nixos-deploy"
  version         = "1.0.1"
  attribute       = ".#nixosConfigurations.myhost"
  target_host     = "192.168.1.100"
  build_on_target = false
  sops_file       = "${path.module}/sops.yaml"
  allow_unfree    = true
  extra_triggers  = [var.instance.mac_address]
}
```

**Without sops (minimal):**

```hcl
module "deploy" {
  source      = "plumelo/deploy/nixos//modules/nixos-deploy"
  version     = "1.0.1"
  attribute   = ".#nixosConfigurations.myhost"
  target_host = "192.168.1.100"
}
```

## Outputs

- `derivation` — Derivation information
- `sops_id` — Sops deploy resource ID (if sops enabled)