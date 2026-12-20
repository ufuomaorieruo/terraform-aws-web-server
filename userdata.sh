#!/bin/bash

# Update packages and install Apache
dnf install -y httpd

# Start Apache and enable it at boot
systemctl start httpd
systemctl enable httpd

# Create the website homepage
cat > /var/www/html/index.html <<'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>My Terraform Project</title>
    <style>
        body {
            background: #0f172a;
            color: white;
            text-align: center;
            font-family: Arial;
            padding-top: 120px;
        }

        h1 {
            color: #38bdf8;
        }
    </style>
</head>
<body>
    <h1>Infrastructure Deployed Successfully!</h1>
    <h2>My First AWS Terraform Project</h2>
    <p>Provisioned using Infrastructure as Code.</p>
    <p>Powered by AWS and Terraform.</p>
</body>
</html>
EOF