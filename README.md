# ansible-proxmox-templates

Automates deployment and configuration of Proxmox VE Cloud-Init templates over SSH (`qm` / `pvesh`). Supports **Directory** storage type only.

## Supported Images

- Debian 12, 13
- Ubuntu 22.04, 24.04, 26.04
- AlmaLinux 8.10, 9.7, 10.1

## Notes

- Root SSH login via keys enabled
- `qemu-guest-agent` pre-installed
- Template specs: 2 vCPU (`host`), 4 GB RAM, disk resized via `proxmox_disk_size`

## Variables

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `proxmox_target` | `str` | `"all"` | `all` or comma-separated template names to deploy |
| `proxmox_ci_hash_root_pass` | `str` | `""` | SHA-512 hashed root password for Cloud-Init |
| `proxmox_ci_ssh_pub_key` | `str` | `""` | Public SSH key for root via Cloud-Init |
| `proxmox_vm_network` | `str` | `"virtio,bridge=vmbr0"` | Network interface parameters passed to `--net0` |
| `proxmox_name_storage` | `str` | `"local"` | Proxmox storage ID |
| `proxmox_disk_size` | `str` | `"+50G"` | Disk resize value |

## Usage

```sh
# Deploy all templates
ansible-playbook -i inventory.yml playbook.yml --ask-vault-pass

# Deploy specific template(s)
ansible-playbook -i inventory.yml playbook.yml -e proxmox_target=debian-12 --ask-vault-pass

# or run 
bootstrap.sh
```

## License

MIT