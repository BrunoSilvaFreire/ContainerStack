# ContainerStack

Ansible playbooks for a rootful shared-container runtime stack: **containerd + nerdctl + BuildKit + k3s** — a
[Docker](https://www.docker.com/) alternative where every component talks to a single containerd daemon.

## Architecture

```
                         containerd.sock
                    ┌──────────────────────┐
                    │     containerd        │
                    │  (containerd.io from  │
                    │   Docker APT repo)    │
                    └───┬──────┬───────┬────┘
            ┌───────────┘      │       └───────────┐
            v                  v                   v
   ┌──────────────┐  ┌──────────────┐  ┌──────────────────┐
   │   nerdctl    │  │   BuildKit   │  │       k3s        │
   │              │  │              │  │                  │
   │ • run        │  │ • build      │  │ • Kubernetes API │
   │ • compose    │  │ • buildctl   │  │ • flannel CNI    │
   │ • images     │  │              │  │ • bundled tools  │
   └──────────────┘  └──────────────┘  └──────────────────┘
```

A single containerd daemon powers standalone OCI containers (`nerdctl`), image builds (`BuildKit`), and a
full Kubernetes control plane (`k3s`). No Docker Engine required.

## What You Get

- **Standalone containers** — `nerdctl run`, `nerdctl compose`, `nerdctl images`
- **Image builds** — BuildKit integrated with containerd, socket at `/run/buildkit/buildkitd.sock`
- **Kubernetes** — single-node k3s consuming the host containerd socket directly
- **Shared image namespace** — a helper script (`nerdctl-k3s-build`) builds into the `k8s.io` namespace
- **Image pinning** — a systemd timer prevents kubelet GC for images from configured registries

## Prerequisites

- Debian or Ubuntu amd64 host
- `sudo` access (playbook uses `become: true`)
- Python 3 and `venv` available

## Quick Start

```bash
git clone git@github.com:BrunoSilvaFreire/ContainerStack.git
cd ContainerStack
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt

# optional: copy override.yml.example to override.yml and customize
cp override.yml.example override.yml

.venv/bin/ansible-playbook install.yml --ask-become-pass
```

## Customization

Copy `override.yml.example` to `override.yml` and edit any value you want to override:

```yaml
# override.yml
kubeconfig_owner: "myuser"
nerdctl_version: "2.3.0"
k3s_channel: "latest"
```

All defaults live in `group_vars/all.yml`. Only values in `override.yml` are applied on top.

## Uninstall

```bash
.venv/bin/ansible-playbook uninstall.yml --ask-become-pass
```

## Notes

- Images intended for Kubernetes should be built into the `k8s.io` namespace.
  The helper installed at `/usr/local/bin/nerdctl-k3s-build` wraps that correctly.
- The playbook manages the k3s integration through `/etc/containerd/conf.d/99-container-stack.toml`.
- `containerd.io` is installed via Docker's Debian APT repository.
- `nerdctl` and BuildKit are installed from upstream GitHub release archives.

## License

MIT — see [LICENSE](LICENSE).
