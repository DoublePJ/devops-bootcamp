# 🏗️ Infrastructure & DevOps Bootcamp  
**Class 1–2: สร้าง Infrastructure และ Automate ด้วย Terraform**

---

## 📖 หัวข้อการเรียนรู้

### 1. ทำความรู้จัก Infrastructure และองค์ประกอบหลัก
- 🌐 **Network** – การเชื่อมต่อและการสื่อสารของระบบ  
- 💻 **Compute** – เครื่องเซิร์ฟเวอร์หรือ VM ที่ใช้ประมวลผล  
- 💾 **Storage** – พื้นที่จัดเก็บข้อมูล  
- ☁️ **Cloud Components** – เช่น VPC, NAT Gateway, Subnet, Peering  

> 🔎 เราจะใช้ **Google Cloud Platform (GCP)** เป็นหลัก และมีภาพ Diagram Infra ประกอบ (อยู่ในโฟลเดอร์ `image/`)
![image description](/image/infra.png)

---

### 2. สร้าง Infrastructure ด้วย Terraform
ในส่วนนี้เราจะใช้ **Terraform** เพื่อ Automate การสร้าง Resource บน GCP

- สร้าง **VPC, Subnet, NAT, VPC Peering**
- Provision **Service** เช่น  
  - Kubernetes (GKE)  
  - VM Servers (API Gateway, VPN, Jenkins, Tooling)  
  - Cloud Scheduler  

---

## ⚙️ การเตรียมเครื่องมือ
ก่อนเริ่มต้องติดตั้ง:  
- [Terraform CLI](https://developer.hashicorp.com/terraform/downloads)  
- [gcloud CLI](https://cloud.google.com/sdk/docs/install)  
- สิทธิ์ใน GCP Project (Service Account หรือ IAM ที่มีสิทธิ์ `Owner` / `Editor`)  

---

## 🚀 ขั้นตอนการทำงาน

### 1. สร้าง **Network (VPC, Subnet, NAT, VPC Peering)**

```bash
cd day-1/1.gcp_vpc

# เริ่มต้น Terraform
terraform init

# ตรวจสอบ Plan ก่อน Deploy
terraform plan

# สร้าง Infrastructure
terraform apply -auto-approve
```

### 2. สร้าง VM Instance (Internal Server)

```bash
cd day-1/2.vm-instance/internal

# เริ่มต้น Terraform
terraform init

# ตรวจสอบ Plan ก่อน Deploy
terraform plan

# สร้าง Infrastructure
terraform apply -auto-approve
```

### 3. สร้าง Production (GKE Cluster)

```bash
cd day-1/2.vm-instance/prod

# เริ่มต้น Terraform
terraform init

# ตรวจสอบ Plan ก่อน Deploy
terraform plan

# สร้าง Infrastructure
terraform apply -auto-approve
```

### 4. ติดตั้งและตั้งค่า Tools DevOps
🛡️ VPN Server (Pritunl + OpenVPN + MongoDB)
```
sudo tee /etc/apt/sources.list.d/mongodb-org.list << EOF
deb [ signed-by=/usr/share/keyrings/mongodb-server-8.0.gpg ] https://repo.mongodb.org/apt/ubuntu noble/mongodb-org/8.0 multiverse
EOF

sudo tee /etc/apt/sources.list.d/openvpn.list << EOF
deb [ signed-by=/usr/share/keyrings/openvpn-repo.gpg ] https://build.openvpn.net/debian/openvpn/stable noble main
EOF

sudo tee /etc/apt/sources.list.d/pritunl.list << EOF
deb [ signed-by=/usr/share/keyrings/pritunl.gpg ] https://repo.pritunl.com/stable/apt noble main
EOF

sudo apt --assume-yes install gnupg
curl -fsSL https://www.mongodb.org/static/pgp/server-8.0.asc | sudo gpg -o /usr/share/keyrings/mongodb-server-8.0.gpg --dearmor --yes

curl -fsSL https://swupdate.openvpn.net/repos/repo-public.gpg | sudo gpg -o /usr/share/keyrings/openvpn-repo.gpg --dearmor --yes

curl -fsSL https://raw.githubusercontent.com/pritunl/pgp/master/pritunl_repo_pub.asc | sudo gpg -o /usr/share/keyrings/pritunl.gpg --dearmor --yes

sudo apt update
sudo apt --assume-yes install pritunl openvpn mongodb-org wireguard wireguard-tools

sudo ufw disable
sudo systemctl start pritunl mongod
sudo systemctl enable pritunl mongod

```

Jenkins (CI/CD Server)

```
sudo wget -O /usr/share/keyrings/jenkins-keyring.asc \
  https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key

echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] \
  https://pkg.jenkins.io/debian-stable binary/" | sudo tee \
  /etc/apt/sources.list.d/jenkins.list > /dev/null

sudo apt-get update
sudo apt-get install -y jenkins maven
sudo apt update
sudo apt install -y fontconfig openjdk-17-jre 

sudo systemctl enable jenkins
sudo systemctl start jenkins

# Plugin & Tools เสริม

# install docker
sudo apt update
sudo apt install docker.io
sudo usermod -aG docker ${USER}
sudo chmod 777 /var/run/docker.sock

# install maven
sudo apt install maven
mvn -v

# install trivy (Security Scan)
sudo apt-get install wget apt-transport-https gnupg lsb-release
wget -qO - https://aquasecurity.github.io/trivy-repo/deb/public.key | gpg --dearmor | sudo tee /usr/share/keyrings/trivy.gpg > /dev/null
echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb $(lsb_release -sc) main" | sudo tee -a /etc/apt/sources.list.d/trivy.list
sudo apt-get update
sudo apt-get install trivy

```

Gilab
```
sudo apt update
sudo apt install ca-certificates curl openssh-server postfix tzdata perl
curl https://packages.gitlab.com/install/repositories/gitlab/gitlab-ee/script.deb.sh | sudo bash

apt-get install gitlab-ee

sudo nano /etc/gitlab/gitlab.rb

external_url = "http://gitlab.domain.com"

sudo gitlab-ctl reconfigure

```

install docker, docker compose
```

sudo apt-get update
sudo apt-get install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update

sudo apt-get install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

🚀 ArgoCD (GitOps Deployment)
```
kubectl create namespace argocd

kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Get Admin Password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d; echo

# Forward Port เพื่อเข้า UI
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Namespace สำหรับ Application
kubectl create namespace application

```
🔑 Authentik (Identity Provider – Docker Compose)
```
cd day-1/tool/authentik

echo "PG_PASS=$(openssl rand -base64 36 | tr -d '\n')" >> .env
echo "AUTHENTIK_SECRET_KEY=$(openssl rand -base64 60 | tr -d '\n')" >> .env
echo "AUTHENTIK_ERROR_REPORTING__ENABLED=true" >> .env

docker compose up -d
```


📊 SonarQube (Code Quality – Docker Compose)
```
cd day-1/tool/sonaqube
docker network create sonarqube
sudo nano /etc/sysctl.conf
vm.max_map_count=262144
sudo sysctl -p
docker compose up -d
```

downloads
```
curl https://gitlab.com/wenwen6046/devops-bootcamp/-/raw/main/day-1/tool/sonaqube/docker-compose.yml -o docker-compose.yml
curl https://gitlab.com/wenwen6046/devops-bootcamp/-/raw/main/day-1/tool/observability/docker-compose.yml -o docker-compose.yml
curl https://gitlab.com/wenwen6046/devops-bootcamp/-/raw/main/day-1/tool/observability/tempo.yaml -o tempo.yaml
curl https://gitlab.com/wenwen6046/devops-bootcamp/-/raw/main/day-1/tool/authentik/docker-compose.yml -o docker-compose.yml
```

### 4. Observability เบื้องต้น
```
cd day-1/tool/observability

docker-compose up -d
```

### 5. Vault
install Vault On Kubernetes
```
helm upgrade --install --wait vault-operator oci://ghcr.io/bank-vaults/helm-charts/vault-operator
kubectl kustomize https://github.com/bank-vaults/vault-operator/deploy/rbac | kubectl apply -f -
kubectl apply -f https://raw.githubusercontent.com/bank-vaults/vault-operator/v1.21.0/deploy/examples/cr-raft.yaml
kubectl get pods
```

```
kubectl port-forward vault-0 8200 &

export VAULT_ADDR=https://127.0.0.1:8200

kubectl get secret vault-tls -o jsonpath="{.data.ca\.crt}" | base64 --decode > $PWD/vault-ca.crt

export VAULT_CACERT=$PWD/vault-ca.crt

vault status

export VAULT_TOKEN=$(kubectl get secrets vault-unseal-keys -o jsonpath={.data.vault-root} | base64 --decode)

##
สำหรับ microk8s

microk8s kubectl port-forward vault-0 8200:8200 &

export VAULT_ADDR=https://0.0.0.0:8200

microk8s kubectl get secret vault-tls -o jsonpath="{.data.ca\.crt}" | base64 --decode > $PWD/vault-ca.crt

export VAULT_CACERT=$PWD/vault-ca.crt

export VAULT_TOKEN=$(microk8s kubectl get secrets vault-unseal-keys -o jsonpath={.data.vault-root} | base64 --decode)

echo $VAULT_TOKEN


```

Deploy Webhook Vault
```
kubectl create namespace vault-infra
kubectl label namespace vault-infra name=vault-infra

helm upgrade --install --wait vault-secrets-webhook oci://ghcr.io/bank-vaults/helm-charts/vault-secrets-webhook --namespace vault-infra

kubectl get pods --namespace vault-infra

```

### 6. Monitoring
Install Prometheus and Grafana on gke
```
kubectl create namespace monitoring
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm install prometheus-operator prometheus-community/kube-prometheus-stack -n monitoring
```
base64 to string
```
echo VEEtN243eU...... | base64 --decode
```

username password สำหรับ grafana
```
user : admin
pass : prom-operator
```

อ้างอิง https://prometheus-community.github.io/helm-charts/

install grafana loki for logging view
```
helm repo add grafana https://grafana.github.io/helm-charts
helm install loki grafana/loki-stack -n monitoring
```
อ้างอิง https://grafana.com/docs/loki/latest/setup/install/helm/install-monolithic/

Host สำหรับใช้เชื่อมต่อ
```
http://loki.monitoring.svc.cluster.local:3100
```


### 7.install ingress
```
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
```

```
helm install nginx-ingress-public ingress-nginx/ingress-nginx \
  --namespace kube-system \
  --set controller.service.type=LoadBalancer \
  --set controller.ingressClass=nginx \
  --set controller.metrics.serviceMonitor.enabled=true \
  --set controller.metrics.serviceMonitor.additionalLabels.release="prometheus-operator" \
  --set controller.service.annotations."cloud\.google\.com/load-balancer-type"="External"

and

helm install nginx-ingress-private ingress-nginx/ingress-nginx \
  --namespace kube-system \
  --set controller.service.type=LoadBalancer \
  --set controller.ingressClass=nginx-internal \
  --set controller.service.annotations."cloud\.google\.com/load-balancer-type"="Internal" \
  --set controller.ingressClassResource.name=nginx-internal \
  --set controller.metrics.serviceMonitor.enabled=true \
  --set controller.metrics.serviceMonitor.additionalLabels.release="prometheus-operator" \
  --set controller.ingressClassResource.controllerValue="k8s.io/ingress-nginx-internal"
```
Create secret
```
kubectl create secret docker-registry gcr-json-key \
  --docker-server=https://asia-southeast1-docker.pkg.dev \
  --docker-username=_json_key \
  --docker-password="$(cat key.json)" \
  --docker-email=gitlab-ci@xxxx.iam.gserviceaccount.com -n application
```