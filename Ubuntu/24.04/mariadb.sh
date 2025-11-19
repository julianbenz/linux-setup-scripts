#!/bin/bash

# This script installs and configures MariaDB on Ubuntu 24.04
read -p "Press [ENTER] to start the MariaDB installation..."

# Update package lists and upgrade existing packages
echo "Updating package lists and upgrading existing packages..."
apt update && apt upgrade -y

# Install MariaDB server and client
echo "Installing MariaDB server and client..."
apt -y install mariadb-server mariadb-client

# Start and enable MariaDB service
echo "Starting and enabling MariaDB service..."
systemctl start mariadb
systemctl enable mariadb

# Secure MariaDB installation
echo "Securing MariaDB installation..."
mysql_secure_installation <<EOF
y
n
y
y
y
y
EOF