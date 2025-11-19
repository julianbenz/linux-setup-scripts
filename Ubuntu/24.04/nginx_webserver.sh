#!/bin/bash
# This script installs and configures an NGINX web server with Domain and SSL (letsencrypt) on Ubuntu 24.04
read -p "Press [ENTER] to start the NGINX Webserver installation..."
read -p "Enter your email address for SSL certificate registration: " e_mail_adress
read -p "Ensure your domain's DNS A record points to this server's IP. Press [ENTER] to continue..."
read -p "Enter your domain name (e.g., example.com): " DOMAIN_NAME 
# Update package lists and upgrade existing packages
echo "Updating package lists and upgrading existing packages..."
apt update && apt upgrade -y
# Install NGINX and required packages
echo "Installing NGINX and required packages..."
apt -y install nginx certbot python3-certbot-nginx
# Configure NGINX for your domain
echo "Configuring NGINX for your domain..."
cat > /etc/nginx/sites-available/$DOMAIN_NAME <<EOF
server {
    listen 80;
    server_name $DOMAIN_NAME;
    root /var/www/html;
    index index.html index.htm index.nginx-debian.html;
    location / {
        try_files \$uri \$uri/ =404;
    }
}
EOF
# Enable the new site and disable the default site
ln -s /etc/nginx/sites-available/$DOMAIN_NAME /etc/nginx/sites-enabled
rm /etc/nginx/sites-enabled/default
# Test NGINX configuration and reload to apply changes
echo "Testing NGINX configuration and reloading to apply changes..."
nginx -t && systemctl reload nginx
# Obtain and install SSL certificate using Certbot
echo "Obtaining and installing SSL certificate using Certbot..."
certbot --nginx -d $DOMAIN_NAME --non-interactive --agree-tos -m $e_mail_adress  
# Set up automatic renewal of SSL certificates
echo "Setting up automatic renewal of SSL certificates..."
echo "0 3 * * * /usr/bin/certbot renew --quiet" >> /etc/crontab
# Restart NGINX to finalize setup
systemctl restart nginx
echo "NGINX web server installation and configuration completed successfully!"
echo "You can access your website at https://$DOMAIN_NAME"  
