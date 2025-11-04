output "endpoint_ids" { 
  value = { for k, v in aws_vpc_endpoint.gateway : k => v.id }
}
output "endpoint_arns" { 
  value = { for k, v in aws_vpc_endpoint.gateway : k => v.arn }
}

