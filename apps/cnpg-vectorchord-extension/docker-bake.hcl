target "docker-metadata-action" {}

variable "VERSION" {
  // renovate: datasource=github-releases depName=tensorchord/VectorChord
  default = "0.5.3"
}

variable "PG_VERSION" {
  default = "18"
}

variable "SOURCE" {
  default = "https://github.com/tensorchord/VectorChord"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    PG_VERSION = "${PG_VERSION}"
  }
  labels = {
    "org.opencontainers.image.source" = "${SOURCE}"
  }
}

target "image-local" {
  inherits = ["image"]
  output = ["type=docker"]
}

target "image-all" {
  inherits = ["image"]
  platforms = [
    "linux/amd64",
    "linux/arm64"
  ]
}
