# Kyro drift-fix QA fixture (zz-kyro-drift-storm): 25 local files. Files are gone on every new
# runner, so a plan always shows 25 to create (a drift storm).

terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

resource "local_file" "storm" {
  count    = 25
  filename = "${path.module}/storm/file-${count.index}.txt"
  content  = "zz-kyro-drift-storm file ${count.index}\n"
}
