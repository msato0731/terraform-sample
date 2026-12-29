resource "google_pubsub_topic" "app" {
  project = var.project_id
  name    = "app-events"
}

resource "google_pubsub_subscription" "app" {
  project = var.project_id
  name    = "app-events-sub"
  topic   = google_pubsub_topic.app.id
}
