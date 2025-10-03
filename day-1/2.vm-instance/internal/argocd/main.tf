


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
    ports    = ["22" , "443" , "80" , "8080"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["${var.name_server}-firewall"]
}

resource "google_compute_instance" "vm_public_ip" {
  name          = var.name_server
  machine_type  = var.machine_type
  zone          = "${var.region}-a"

  boot_disk {
    initialize_params {
      image = var.image
      size = 50
    }
  }

  network_interface {
    network = var.vpc
    subnetwork = var.subnet
    network_ip = google_compute_address.private_ip.address
  }
  metadata = {
    sshKeys = "ubuntu:${file(var.file_account)}"
  }

  tags = ["${var.name_server}-firewall"]

  metadata_startup_script = <<-EOF
    #!/bin/bash
    # Update package list

     wget -O /usr/share/keyrings/jenkins-keyring.asc \
       https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key
     echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc]" \
       https://pkg.jenkins.io/debian-stable binary/ | sudo tee \
       /etc/apt/sources.list.d/jenkins.list > /dev/null
    
    apt-get update
    apt-get install -y jenkins maven

    apt update
    apt install -y fontconfig openjdk-17-jre 

    systemctl enable jenkins
    systemctl start jenkins

    iptables -t nat -A PREROUTING -p tcp --dport 80 -j REDIRECT --to-port 8080
    iptables -t nat -A OUTPUT -p tcp --dport 80 -j REDIRECT --to-port 8080
    
  EOF

}