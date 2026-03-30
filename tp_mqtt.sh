#!/bin/bash

echo "Start"
sudo apt update && sudo apt upgrade -y
sudo apt install -y curl gnupg2 ca-certificates software-properties-common lsb-release docker.io docker-compose mosquitto-clients net-tools

sudo systemctl enable --now docker

sudo add-apt-repository ppa:mosquitto-dev/mosquitto-ppa -y
sudo apt update && sudo apt install -y mosquitto mosquitto-clients
sudo systemctl enable --now mosquitto

sudo bash -c 'echo "allow_anonymous false" >> /etc/mosquitto/mosquitto.conf'
sudo bash -c 'echo "password_file /etc/mosquitto/passwd" >> /etc/mosquitto/mosquitto.conf'
sudo mosquitto_passwd -c /etc/mosquitto/passwd user1

sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
-keyout /etc/mosquitto/server.key -out /etc/mosquitto/server.crt \
-subj "/CN=localhost"

sudo bash -c 'cat <<EOF >> /etc/mosquitto/mosquitto.conf

listener 8883
cafile /etc/mosquitto/server.crt
certfile /etc/mosquitto/server.crt
keyfile /etc/mosquitto/server.key
EOF'

sudo bash -c 'cat <<EOF > /etc/mosquitto/aclfile
user user1
topic readwrite test/#
topic read maison/temperature
EOF'

sudo bash -c 'echo "acl_file /etc/mosquitto/aclfile" >> /etc/mosquitto/mosquitto.conf'

sudo systemctl restart mosquitto

mkdir -p ~/mqtt-docker
cd ~/mqtt-docker

cat <<EOF > docker-compose.yml
version: '3.8'
services:
  mqtt-broker:
    image: eclipse-mosquitto:2.0
    ports:
      - "1883:1883"
      - "9001:9001"
    volumes:
      - ./mosquitto.conf:/mosquitto/config/mosquitto.conf:ro
      - mosquitto_data:/mosquitto/data
volumes:
  mosquitto_data:
EOF

echo "done"
