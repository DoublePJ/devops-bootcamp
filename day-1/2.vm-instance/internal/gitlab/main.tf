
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
  
  allow_stopping_for_update = true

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
    
  EOF

}