locals {
  node_name           = "koko-pve2"
  tags                = ["dev"]
  main_disk_datastore = "data2"
  main_disk_size      = 40
  main_disk_discard   = "ignore"
  main_disk_backup    = false
}