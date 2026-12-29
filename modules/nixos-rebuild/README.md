# nixos-rebuild

Runs `nixos-rebuild switch` against a remote host over SSH. Uses `--flake` to deploy the specified attribute.

## Example Usage

```hcl
module "deploy" {
  source          = "plumelo/deploy/nixos//modules/nixos-rebuild"
  version         = "1.0.1"
  attribute       = ".#nixosConfigurations.myhost"
  target_host     = "192.168.1.100"
  target_user     = "root"
  build_on_target = false
  triggers        = [module.nix_build.out]
}
```

Set `build_on_target = true` to build the closure on the target host (`--build-host target_user@target_host`) instead of locally. The target must have Nix with flakes enabled and access to fetch its inputs. Do not enable this when deploying outputs already built locally with `nix-build`.