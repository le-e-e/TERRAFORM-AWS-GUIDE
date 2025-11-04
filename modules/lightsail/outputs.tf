output "instance_id" { value = aws_lightsail_instance.main.id }
output "public_ip" { value = aws_lightsail_static_ip.main.ip_address }

