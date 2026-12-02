variable "IMAGE_NAME" {
  default = "sinfallas/karatelabs"
}

variable "VERSION" {
  default = "2.1.4"
}

variable "BUILD_DATE" {
  default = ""
}

variable "HOST_PLATFORM" {
  default = "linux/amd64"
}

variable "PLATFORMS" {
  default = "linux/arm64,linux/amd64"
}

group "default" {
  targets = ["validate"]
}

target "_common" {
  context    = "."
  dockerfile = "Dockerfile"
  pull       = true
  args = {
    BUILD_DATE           = BUILD_DATE != "" ? BUILD_DATE : timestamp()
    KARATE_IMAGE_VERSION = VERSION
  }
}

target "validate" {
  inherits  = ["_common"]
  platforms = [HOST_PLATFORM]
  tags      = ["${IMAGE_NAME}:validate"]
  output    = ["type=docker,compression=uncompressed"]
}

target "validate-arm64" {
  inherits  = ["_common"]
  platforms = ["linux/arm64"]
  tags      = ["${IMAGE_NAME}:validate-arm64"]
  output    = ["type=docker,compression=uncompressed"]
}

target "release" {
  inherits  = ["_common"]
  platforms = split(",", PLATFORMS)
  tags = [
    "${IMAGE_NAME}:${VERSION}",
    "${IMAGE_NAME}:latest",
  ]
}
