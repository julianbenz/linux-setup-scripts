#!/bin/bash
#This script installs and configures an Apache web server with Domain and SSL (letsencrypt) on Ubuntu 24.04
read -p "Press [ENTER] to start the Apache Webserver installation..."
read -p "Enter your email address for SSL certificate registration: " e_mail_adress
read -p "Ensure your domain's DNS A record points to this server's IP. Press [ENTER] to continue..."
read -p "Enter your domain name (e.g., example.com): " DOMAIN_NAME

# Update package lists and upgrade existing packages
echo "Updating package lists and upgrading existing packages..."
apt update && apt upgrade -y
# Install Apache and required packages
echo "Installing Apache and required packages..."
apt -y install apache2 apache2-utils certbot python3-certbot-apache
# Enable Apache modules
echo "Enabling Apache modules..."
a2enmod rewrite headers ssl
# Configure Apache for your domain
echo "Configuring Apache for your domain..."
cat > /etc/apache2/sites-available/$DOMAIN_NAME.conf <<EOF
<VirtualHost *:80>
    ServerAdmin admin@$DOMAIN_NAME
    ServerName $DOMAIN_NAME
    DocumentRoot /var/www/html
    ErrorLog \${APACHE_LOG_DIR}/error.log
    CustomLog \${APACHE_LOG_DIR}/access.log combined
</VirtualHost>
EOF
# Enable the new site and disable the default site
a2ensite $DOMAIN_NAME.conf
a2dissite 000-default.conf
# Reload Apache to apply changes
echo "Reloading Apache to apply changes..."
systemctl reload apache2
# Obtain and install SSL certificate using Certbot
echo "Obtaining and installing SSL certificate using Certbot..."
certbot --apache -d $DOMAIN_NAME --non-interactive --agree-tos -m $e_mail_adress  
# Set up automatic renewal of SSL certificates
echo "Setting up automatic renewal of SSL certificates..."
echo "0 3 * * * /usr/bin/certbot renew --quiet" >> /etc/crontab
# Restart Apache to finalize setup
systemctl restart apache2
echo "Apache web server installation and configuration completed successfully!"
echo "You can access your website at https://$DOMAIN_NAME"