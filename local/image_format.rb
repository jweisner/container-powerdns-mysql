# frozen_string_literal: true

# Podman's default OCI image format drops HEALTHCHECK; the docker format keeps it.
ENV['BUILDAH_FORMAT'] ||= 'docker'
