
resource "google_compute_address" "public_ip" {
  name = "${var.name_server}-public-ip"
  region = var.region
  address_type = "EXTERNAL"
}

resource "google_compute_address" "private_ip" {
  name = "${var.name_server}-private-ip"
  region = var.region
  subnetwork = var.subnet
  address = var.ip_address
  address_type = "INTERNAL"
}

resource "google_compute_firewall" "ssh-allow" {
  name    = "${var.name_server}-firewall"
  network = var.vpc

  allow {
    protocol = "tcp"
    ports    = ["22" , "443" , "80" , "9700"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["${var.name_server}-firewall"]
}

resource "google_compute_firewall" "port-allow" {
  name    = "${var.name_server}-port-firewall"
  network = var.vpc

  allow {
    protocol = "udp"
    ports    = ["53" , "500" , "1194-1198" , "4500"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["${var.name_server}-port-firewall"]
}



resource "google_compute_instance" "vm_public_ip" {
  name          = var.name_server
  machine_type  = var.machine_type
  zone          = "${var.region}-a"

  boot_disk {
    initialize_params {
      image = var.image
      size = 20
    }
  }

  network_interface {
    network = var.vpc
    subnetwork = var.subnet
    network_ip = google_compute_address.private_ip.address
    access_config {
      nat_ip = google_compute_address.public_ip.address
    }
  }
  metadata = {
    sshKeys = "ubuntu:${file(var.file_account)}"
  }

  tags = ["${var.name_server}-firewall", "${var.name_server}-port-firewall"]

  # metadata_startup_script = <<-EOT
  #   #!/bin/bash
  #   # Update package list

  #    tee /etc/apt/sources.list.d/mongodb-org.list <<EOL
  # deb [ signed-by=/usr/share/keyrings/mongodb-server-8.0.gpg ] https://repo.mongodb.org/apt/ubuntu noble/mongodb-org/8.0 multiverse
  # EOL

  #    tee /etc/apt/sources.list.d/openvpn.list <<EOL
  # deb [ signed-by=/usr/share/keyrings/openvpn-repo.gpg ] https://build.openvpn.net/debian/openvpn/stable noble main
  # EOL

  #    tee /etc/apt/sources.list.d/pritunl.list <<EOL
  # deb [ signed-by=/usr/share/keyrings/pritunl.gpg ] https://repo.pritunl.com/stable/apt noble main
  # EOL

  #    apt --assume-yes install gnupg

  #   curl -fsSL https://www.mongodb.org/static/pgp/server-8.0.asc |  gpg -o /usr/share/keyrings/mongodb-server-8.0.gpg --dearmor --yes
  #   curl -fsSL https://swupdate.openvpn.net/repos/repo-public.gpg |  gpg -o /usr/share/keyrings/openvpn-repo.gpg --dearmor --yes
  #   curl -fsSL https://raw.githubusercontent.com/pritunl/pgp/master/pritunl_repo_pub.asc |  gpg -o /usr/share/keyrings/pritunl.gpg --dearmor --yes

  #    apt update
  #    apt --assume-yes install pritunl openvpn mongodb-org wireguard wireguard-tools

  #    ufw disable

  #    systemctl start pritunl mongod
  #    systemctl enable pritunl mongod
  # EOT


}