#!/usr/bin/env bash
# Made by Sinfallas <sinfallas@yahoo.com>
# Licence: GPL-2
CURRENT_DATE=$(date -u +'%Y-%m-%dT%H:%M:%SZ')
version="2.1.4"

if [[ "$EUID" = "0" ]]; then
	echo -e "\e[00;31mERROR: NO debe ser root.\e[00m"
	exit 1
fi

docker run --privileged --rm tonistiigi/binfmt --install all
docker buildx create --name container-builder --driver docker-container --bootstrap --use
docker buildx build --platform linux/arm64,linux/amd64 --build-arg BUILD_DATE=$CURRENT_DATE --push -t sinfallas/karatelabs:"$version" --builder=container-builder -f Dockerfile .
docker buildx build --platform linux/arm64,linux/amd64 --build-arg BUILD_DATE=$CURRENT_DATE --push -t sinfallas/karatelabs:latest --builder=container-builder -f Dockerfile .

echo "finalizado..."
exit 0
