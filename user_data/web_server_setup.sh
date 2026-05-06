#!/bin/bash
# Web Server Setup Script - Installs and configures Apache

# Update system packages
yum update -y

# Install Apache web server
yum install -y httpd

# Enable Apache to start automatically on reboot
systemctl enable httpd

# Start Apache immediately
systemctl start httpd

# Get the EC2 Instance ID from the metadata service
INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)
AVAILABILITY_ZONE=$(curl -s http://169.254.169.254/latest/meta-data/placement/availability-zone)

# Create a simple HTML page showing instance info
cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TechCorp Web Server</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            margin: 0;
            background-color: #f0f4f8;
        }
        .card {
            background: white;
            border-radius: 12px;
            padding: 40px 60px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.1);
            text-align: center;
        }
        h1 { color: #2d3748; }
        .badge {
            display: inline-block;
            background: #48bb78;
            color: white;
            padding: 8px 20px;
            border-radius: 20px;
            margin: 10px 0;
            font-size: 14px;
        }
        .info { color: #718096; margin-top: 20px; font-size: 14px; }
    </style>
</head>
<body>
    <div class="card">
        <h1>🚀 TechCorp Web Application</h1>
        <p class="badge">✅ Server is Running</p>
        <div class="info">
            <p><strong>Instance ID:</strong> $INSTANCE_ID</p>
            <p><strong>Availability Zone:</strong> $AVAILABILITY_ZONE</p>
        </div>
    </div>
</body>
</html>
EOF

# Enable password-based SSH so bastion can connect
echo 'ec2-user:TechCorp@2024!' | chpasswd
sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl restart sshd

echo "Web server setup complete!"
