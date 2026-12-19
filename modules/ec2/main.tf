
resource "aws_instance" "web" {
  ami                    = "ami-0289fb51d2622c012"
  instance_type          = "t3.micro"
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.security_group_id]

  associate_public_ip_address = true

  user_data = <<-EOF
              #!/bin/bash
              dnf install -y httpd
              systemctl enable httpd
              systemctl start httpd

              echo "<h1>AWS Terraform Automation Project</h1>" > /var/www/html/index.html
              echo "<p>Successfully deployed using Terraform</p>" >> /var/www/html/index.html
              EOF

  root_block_device {
    volume_size           = 8
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name      = "${var.project_name}-web-server"
    Project   = var.project_name
    ManagedBy = "Terraform"
  }

  lifecycle {
    prevent_destroy = true
  }
}
