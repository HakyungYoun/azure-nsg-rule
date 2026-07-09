locals {
  # NSG 규칙들을 "nsg_key.rule_key" 형태로 펼침
  flattened_nsg_rules = merge([
    for nsg_key, nsg_cfg in var.nsg_configurations : {
      for rule_key, rule in nsg_cfg.rules :
      "${nsg_key}.${rule_key}" => merge(rule, {
        nsg_key = nsg_key
      })
    }
  ]...)
}

resource "azurerm_network_security_rule" "rules" {
  for_each = local.flattened_nsg_rules

  name                        = each.value.name
  priority                    = each.value.priority
  direction                   = each.value.direction
  access                      = each.value.access
  protocol                    = each.value.protocol
  source_port_range           = each.value.source_port_range
  destination_port_range      = each.value.destination_port_range
  source_address_prefix       = each.value.source_address_prefix
  destination_address_prefix  = each.value.destination_address_prefix

  resource_group_name         = var.nsg_configurations[each.value.nsg_key].resource_group_name
  network_security_group_name = var.nsg_configurations[each.value.nsg_key].nsg_name
}