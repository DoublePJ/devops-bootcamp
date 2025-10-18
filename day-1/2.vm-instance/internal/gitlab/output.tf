output "config" {
  value = {
    private_ip = google_compute_address.private_ip.address
  }
}