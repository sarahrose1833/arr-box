#!/usr/bin/env bash
set -euo pipefail

MEDIA_DIR="/media"

echo "Removing conflicting Docker/container packages (if present)..."
sudo dnf remove -y \
  docker \
  docker-client \
  docker-client-latest \
  docker-common \
  docker-latest \
  docker-latest-logrotate \
  docker-logrotate \
  docker-selinux \
  docker-engine-selinux \
  docker-engine || true

echo "Adding Docker CE repository for Fedora..."
sudo dnf config-manager addrepo --from-repofile https://download.docker.com/linux/fedora/docker-ce.repo

echo "Upgrading system packages..."
sudo dnf upgrade --assumeyes

echo "Installing Docker Engine and Docker Compose plugin..."
sudo dnf install --assumeyes \
  docker-ce \
  docker-ce-cli \
  containerd.io \
  docker-buildx-plugin \
  docker-compose-plugin

echo "Enabling and starting Docker..."
sudo systemctl enable --now docker

echo "Ensuring ${MEDIA_DIR} exists..."
sudo mkdir -p "${MEDIA_DIR}"

for dir in TV Movies downloads config; do
  if [ -d "./${dir}" ]; then
    if [ -e "${MEDIA_DIR}/${dir}" ]; then
      echo "Skipping ./${dir}: ${MEDIA_DIR}/${dir} already exists."
    else
      echo "Moving ./${dir} to ${MEDIA_DIR}/${dir}..."
      sudo mv "./${dir}" "${MEDIA_DIR}/"
    fi
  else
    echo "Creating ${MEDIA_DIR}/${dir}..."
    sudo mkdir -p "${MEDIA_DIR}/${dir}"
  fi
done

echo "Ensuring config subdirectories exist for doplarr and flaresolverr..."
sudo mkdir -p "${MEDIA_DIR}/config/doplarr" "${MEDIA_DIR}/config/flaresolverr"

echo ""
echo "Setup complete!"
echo "Before starting the stack:"
echo "  1. Configure WireGuard in ${MEDIA_DIR}/config/qbittorrent/ and verify LAN_NETWORK in compose.yaml."
echo "  2. Update PUID, PGID, TZ (optional, via .env or compose.yaml), and any Doplarr API tokens."
echo "  3. Edit ./mafl/config.yml with your own service URLs."
echo "  4. Start the containers with: docker compose up -d"
