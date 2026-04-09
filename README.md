# Koko Example
This repo has the files needed to install and configure my home server (`koko`) in just a few minutes using Ansible, Terragrunt and OpenTofu.

### Prerequisites
- Ansible, tofu and terragrunt installed in your local machine
- All secret and config files in `/bkp/tofu`
- Proxmox running in the server

## OpenTofu (External Services)
### Deploy Cloudflare DNS config
```sh
cd tofu/cloudflare
tofu init -backend-config=/bkp/tofu/backend.hcl
tofu plan -var-file=/bkp/tofu/cloudflare/terraform.tfvars
tofu apply -var-file=/bkp/tofu/cloudflare/terraform.tfvars
```

### Deploy OVH config
```sh
cd tofu/ovh
tofu init -backend-config=/bkp/tofu/backend.hcl
tofu plan -var-file=/bkp/tofu/ovh/terraform.tfvars
tofu apply -var-file=/bkp/tofu/ovh/terraform.tfvars
```

## Configure Proxmox
### Ansible
```bash
$ cd ~nahuel
$ git clone https://github.com/matandomuertos/koko.git
$ cd koko/ansible
$ ansible-galaxy install -r requirements.yml
$ ansible-playbook playbooks/init-kokopve.yml -i inventories/hosts.yml --ask-become-pass
```
- The `--ask-become-pass` option is required if your user is not root.
- You can run with `--check --diff` to see what changes would be applied without making them.
- If `koko` is already configured, you can change `--ask-become-pass` for `--extra-vars "@/bkp/ansible/secrets.yml"`

### Terragrunt
#### Deploy Proxmox Base config
```sh
cd tofu/proxmox_base
tofu init -backend-config=/bkp/tofu/backend.hcl
tofu plan -var-file=/bkp/tofu/proxmox/terraform.tfvars
tofu apply -var-file=/bkp/tofu/proxmox/terraform.tfvars
```

#### Deploy Proxmox VMs
```sh
cd tofu/proxmox
terragrunt run --all plan
terragrunt run --all apply
```

## Configure Koko server
```bash
$ cd ~nahuel
$ git clone https://github.com/matandomuertos/koko.git
$ cd koko/ansible
$ ansible-playbook playbooks/init-koko.yml -i inventories/hosts.yml --ask-become-pass
```

### Post-reboot instructions
- To enable the SkyConnect usb run `sudo modprobe cp210x` in the VM
- With the user `nahuel`, clone koko's repo (`git clone https://github.com/matandomuertos/koko.git`) and run `docker compose --profile prod --env-file /bkp/docker/envs -f ~/koko/docker/apps/docker-compose.yaml up -d` to run all the apps.
- To run all MCP servers run `docker compose --profile prod --env-file /bkp/docker/envs-mcp -f ~/koko/docker/mcp/docker-compose.yaml up -d`

## Docker
### Apps running
#### Apps
- [qBitorrent VPN](https://github.com/binhex/arch-qbittorrentvpn) (prod)
- [Plex](https://hub.docker.com/r/linuxserver/plex) (prod)
- [Gitea](https://hub.docker.com/r/gitea/gitea) (prod)
- [Koko Dashoard](https://github.com/matandomuertos/koko-dashboard) (prod)
- [Vaultwarden](https://github.com/dani-garcia/vaultwarden) (prod)
- [Portainer](https://github.com/portainer/portainer) (prod)
- [Home Assistant](https://github.com/home-assistant) (prod)
- [Timemachine](https://hub.docker.com/r/mbentley/timemachine) (prod)
- [rclone-mount (GDrive)](https://hub.docker.com/r/mumiehub/rclone-mount) (prod)
- [your-spotify](https://github.com/Yooooomi/your_spotify) (prod)
- [NGINX Test web server](https://hub.docker.com/r/nginxdemos/hello/) (prod, dev)

#### Networking
- [Traefik](https://github.com/traefik/traefik) (prod, dev)
- [iPerf3](https://github.com/nerdalert/iperf3) (prod, dev)

#### Monitoring
- [Uptime kuma](https://hub.docker.com/r/louislam/uptime-kuma) (prod)
- [Prometheus Stack (Prom, Alertmanager, Grafana)](https://prometheus.io/) (prod)

#### Exporters
- [node-exporter](https://github.com/prometheus/node_exporter) (prod)
- [cadvisor](https://github.com/google/cadvisor) (prod)
- [qbittorrent-exporter](https://github.com/esanchezm/prometheus-qbittorrent-exporter) (prod)
- [proxmox-exporter](https://github.com/prometheus-pve/prometheus-pve-exporter) (prod)

#### AI
- [n8n](https://github.com/n8n-io/n8n) (prod)
- [openclaw](https://github.com/openclaw) (prod, dev)

#### Apps not running
- [Ollama](https://github.com/ollama/ollama)
- [Open WebUI](https://github.com/open-webui/open-webui)
- [qBitorrent (vanilla)](https://hub.docker.com/r/linuxserver/qbittorrent) - Using VPN version
- [cftunnel](https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/)
- [Pi-hole](https://github.com/pi-hole/docker-pi-hole)
- [rclone-mount (Proton)](https://hub.docker.com/r/mumiehub/rclone-mount) - Moved to rclone cli
- [varnish-exporter](https://github.com/jonnenauha/prometheus_varnish_exporter) (Built manually)
- [Varnish Cache](https://hub.docker.com/_/varnish)
  
#### Apps abandoned
- [Watchover](https://github.com/containrrr/watchtower) - Quite overkill, the crontab works good enough
- [homer](https://github.com/bastienwirtz/homer) - Still prefer my custom dashboard
- [homarr](https://github.com/ajnart/homarr) - Still prefer my custom dashboard
- [cronmaster](https://github.com/fccview/cronmaster) - Web UI too heavy

### MCP Servers running
- [Prometheus](https://github.com/modelcontextprotocol/servers/tree/main/src/prometheus)
- [Terraform](https://github.com/modelcontextprotocol/servers/tree/main/src/terraform)
- [Slack](https://github.com/modelcontextprotocol/servers/tree/main/src/slack)
- [Grafana](https://github.com/grafana/mcp-grafana)

## PBS
- Installed from the ISO manually.
- Removed premium repositories manually.
- Basic config by ansible (`ansible-playbook playbooks/init-pbs.yml -i inventories/hosts.yml --ask-become-pass`).
- Datastore created manually.
- Added manually to Proxmox Cluster.
- VM backups created manually in Promox Cluster.

## Known issues
- Traefik takes a while to validate all the certs and, sometimes, it leaves unneeded entries in Cloudflare DNS.
- Plex is not using TLS, it seems it doesn't like reverse proxies and I was lazy to go deeper to fix it.
- Homeassistant is not running behind Traefik because autodiscovery (mostly Apple devices) needs `network_mode: host` and port `8123` to work.

## What's next
There are a few more apps that could be tested and added to the init script:
- Prometheus/Grafana/Loki (right now the monitoring tool is uptime-kuma)
