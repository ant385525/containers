target "docker-metadata-action" {}

variable "VERSION" {
  // renovate: datasource=custom.fileflows depName=fileflows versioning=loose
  default = "25.10.3.5992"
}

variable "FFMPEG_VERSION" {
  // renovate: datasource=github-releases depName=lawrencecurtis/ffmpeg-fileflows-edition versioning=loose
  default = "7.1.2-nvcc-alpha1"
}

variable "DOVI_TOOL_VERSION" {
  // renovate: datasource=github-releases depName=quietvoid/dovi_tool
  default = "2.3.1"
}

variable "SOURCE" {
  default = "https://github.com/revenz/fileflows"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    FFMPEG_VERSION = "${FFMPEG_VERSION}"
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
