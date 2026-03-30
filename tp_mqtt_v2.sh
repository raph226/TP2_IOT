#!/bin/bash

echo "START"

sudo apt update && sudo apt upgrade -y
sudo apt install -y curl gnupg2 ca-certificates software-properties-common lsb-release docker.io docker-compose mosquitto-clients net-tools

sudo systemctl enable --now docker

sudo add-apt-repository ppa:mosquitto-dev/mosquitto-ppa -y
sudo apt update && sudo apt install -y mosquitto mosquitto-clients
sudo systemctl enable --now mosquitto

sudo bash -c 'cat <<EOF > /etc/mosquitto/mosquitto.conf
allow_anonymous false
password_file /etc/mosquitto/passwd

listener 1883

listener 8883
cafile /etc/mosquitto/server.crt
certfile /etc/mosquitto/server.crt
keyfile /etc/mosquitto/server.key

acl_file /etc/mosquitto/aclfile
EOF'

sudo mosquitto_passwd -c /etc/mosquitto/passwd user1

sudo chown mosquitto:mosquitto /etc/mosquitto/passwd
sudo chmod 640 /etc/mosquitto/passwd

sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
-keyout /etc/mosquitto/server.key -out /etc/mosquitto/server.crt \
-subj "/CN=localhost"

sudo chown mosquitto:mosquitto /etc/mosquitto/server.key
sudo chmod 600 /etc/mosquitto/server.key

sudo chown mosquitto:mosquitto /etc/mosquitto/server.crt
sudo chmod 644 /etc/mosquitto/server.crt

sudo bash -c 'cat <<EOF > /etc/mosquitto/aclfile
user user1
topic readwrite test/#
topic read maison/temperature
EOF'

sudo chown mosquitto:mosquitto /etc/mosquitto/aclfile
sudo chmod 640 /etc/mosquitto/aclfile

sudo systemctl restart mosquitto

mkdir -p ~/mqtt-docker
cd ~/mqtt-docker

sudo cp /etc/mosquitto/mosquitto.conf ./mosquitto.conf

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

echo "DONE"
