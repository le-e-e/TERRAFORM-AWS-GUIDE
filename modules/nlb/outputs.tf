output "nlb_arn" { value = aws_lb.main.arn }
output "nlb_dns_name" { value = aws_lb.main.dns_name }
output "target_group_arn" { value = aws_lb_target_group.main.arn }

