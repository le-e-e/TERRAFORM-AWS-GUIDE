output "domain_identity_arn" {
  value = var.email_identity == "" ? aws_ses_domain_identity.main[0].arn : null
}

output "dkim_tokens" {
  value = var.email_identity == "" ? aws_ses_domain_dkim.main[0].dkim_tokens : null
}

