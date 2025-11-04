output "macie_account_status" {
  value = var.enable ? "Macie 활성화됨" : "Macie 비활성화됨"
}

