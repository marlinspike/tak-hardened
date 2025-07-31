# TAK and FEDHUB on Kubernetes Implementation

## Summary

There are 3 helm charts included in this repo that will enable deployment of TAK on Kubernetes:

1) A Helm chart for TAK Server (takserver)
2) A Helm chart for TAK Federation Hub (takserver-fedhub)
3) A legacy Helm chart that contain TAK server as well as the Federation Hub (govtakkube-helm)

Using this repository you can deploy TAK and Federation hub to any kubernetes cluster.

## Architecture Overview

- [K3S](https://docs.k3s.io), 3-node cluster, installed on [VMWare Photon OS](https://vmware.github.io/photon/docs-v5/)
- [Longhorn](https://longhorn.io), storage for K3S
- [Flux](https://fluxcd.io), GitOps for K3S

## Prerequisites

- A kubernetes cluster
- Appropriate storage classes based on the kind of kubernetes cluster that you are deploying into (see below for specific details on different use cases)
- [Helm](https://helm.sh)

## Installing TAK with the Helm Charts

### TAK Server Installation

Install takserver helm chart in the tak namespace:
`helm install takserver ./takserver -n tak --create-namespace`

### TAK Federation Hub Installation

Install takserver-fedhub helm chart in the tak namespace:
`helm install takserver-fedhub ./takserver-fedhub -n tak --create-namespace`

### Legacy TAK Server and Federation Hub Installation

Install legacy helm chart in the tak namespace:
`helm install takserver ./govtakkube-helm -n tak --create-namespace`

## K3s

### Preparing K3s deployment

- If using docker as the container runtime:
  - <https://docs.k3s.io/advanced?_highlight=docker#using-docker-as-the-container-runtime>
- Install K3S on 3 Photon OS VMs: <https://docs.k3s.io/quick-start>
  - master: `curl -sfL https://get.k3s.io | sh -s - --docker`
  - nodes:
    - `token=<get from master at /var/lib/rancher/k3s/server/token>`
    - `curl -sfL https://get.k3s.io | K3S_URL=https://<master ip>:6443 K3S_TOKEN=$token sh -s - --docker`
  - turn off iptables: `systemctl disable iptables.service; systemctl stop iptables.service`

### Installing Longhorn on K3s (optional)

- install iscisi-utils: `tdnf install -y open-iscsi-devel`
- enable iscsi: `systemctl enable iscsid; systemctl start iscsid`
- `kubectl apply -f https://raw.githubusercontent.com/longhorn/longhorn/v1.5.1/deploy/longhorn.yaml`
- expose longhort UI: `kubectl -n longhorn-system expose service longhorn-frontend --port=8888 --target-port=8000 --type=LoadBalancer --name=my-lh-svc` (TODO: try to patch existing service)
- install NFSv4 client on all nodes
  - <https://longhorn.io/docs/1.6.0/deploy/install/#installing-nfsv4-client>
  - `tdnf install -y nfs-utils nfs-utils-devel`

### Required Values to install on K3s



### Manage K3S outside of cluster

- export the k3s.yaml configuration to your PC
  - `scp <user>@<k3server>:/etc/rancher/k3s/k3s.yaml .`
    - change the server IP to the K3S master
  - export KUBECONFIG to your shell: `export KUBECONFIG=/etc/rancher/k3s/k3s.yaml`
- the K3S API is not exposed outside of cluster for security reasons
  - use `kubectl proxy --address 0.0.0.0 --accept-hosts '.*' &` to access the API server
  - only for dev, do not do this in production

## Other deployment options

- TODO

## GitOps with FLUX

- TODO

## TODO

- [X] Refactor helm chart persistant storage to use Longhorn
- [X] Apply Helm chart for TAK Server and Federation Hub
- [ ] Integrate FLUX for GitOps
- [ ] Integrate continous delivery (CD) from tak.gov
- [ ] Synchronize containers from ACR to local registry using skopeo / harbor
- [ ] Create ingress controller for TAK Server and Federation Hub; consider using Traefik (already in K3S cluster)
- [ ] Backlog feature: integrate vsphere CCM (CPI and CSI) for persistent storage versus longhorn
