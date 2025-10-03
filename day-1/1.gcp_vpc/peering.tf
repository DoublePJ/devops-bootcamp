
# VPC internal peering network to prod
resource "google_compute_network_peering" "internal_prod" {
  name = "${var.vpc_internal}-peering-${var.vpc_prod}"
  network = google_compute_network.vpc_internal.self_link
  peer_network = google_compute_network.vpc_prod.self_link
  import_custom_routes = true
  export_custom_routes = true
  import_subnet_routes_with_public_ip = true
  export_subnet_routes_with_public_ip = true
}

# VPC internal peering network to prod
resource "google_compute_network_peering" "prod_internal" {
  name = "${var.vpc_prod}-peering-${var.vpc_internal}"
  network = google_compute_network.vpc_prod.self_link
  peer_network = google_compute_network.vpc_internal.self_link
  import_custom_routes = true
  export_custom_routes = true
  import_subnet_routes_with_public_ip = true
  export_subnet_routes_with_public_ip = true
}