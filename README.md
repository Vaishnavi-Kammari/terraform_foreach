# Azure 3-Tier VNet + VM Terraform Project (Beginner Friendly)

A simple, modular Terraform project for Azure that builds one VNet with
three subnets — **Frontend**, **Application**, and **Database** — and
one Linux VM in each subnet. Built entirely around `for_each`, kept as
plain and readable as possible.

## Architecture

```
                        ┌─────────────────────────────┐
                        │      Resource Group          │
                        │                               │
                        │   ┌───────────────────────┐   │
                        │   │   VNet (10.0.0.0/16)   │   │
                        │   │                        │   │
                        │   │  ┌──────────────────┐  │   │
                        │   │  │ Frontend subnet   │  │   │
                        │   │  │ 10.0.1.0/24       │  │   │
                        │   │  │  [vm-frontend]    │  │   │
                        │   │  └──────────────────┘  │   │
                        │   │  ┌──────────────────┐  │   │
                        │   │  │ Application subnet│  │   │
                        │   │  │ 10.0.2.0/24       │  │   │
                        │   │  │  [vm-application] │  │   │
                        │   │  └──────────────────┘  │   │
                        │   │  ┌──────────────────┐  │   │
                        │   │  │ Database subnet   │  │   │
                        │   │  │ 10.0.3.0/24       │  │   │
                        │   │  │  [vm-database]    │  │   │
                        │   │  └──────────────────┘  │   │
                        │   └───────────────────────┘   │
                        └─────────────────────────────┘
```

Each VM gets its own NIC, and each NIC connects to exactly one subnet —
Frontend VM to Frontend subnet, Application VM to Application subnet,
Database VM to Database subnet. Nothing shared, nothing crossed.

## Project structure

```
azure-terraform-3tier/
├── main.tf                  # Root module - creates the resource group and calls both modules
├── variables.tf              # Root input variables (subnets map, vms map, etc.)
├── outputs.tf                # Root outputs
├── providers.tf              # azurerm provider setup
├── terraform.tfvars          # Actual values used when you run terraform apply
├── .gitignore                 # Keeps state files and secrets out of git
├── modules/
│   ├── network/
│   │   ├── main.tf           # VNet + subnets (for_each)
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── vm/
│       ├── main.tf           # NICs + VMs (for_each)
│       ├── variables.tf
│       └── outputs.tf
└── README.md
```

## Why `for_each`?

Instead of writing three almost-identical `azurerm_subnet` blocks (one
for Frontend, one for Application, one for Database), we describe them
as a single map and let Terraform loop over it:

```hcl
subnets = {
  "Frontend"    = { address_prefixes = ["10.0.1.0/24"] }
  "Application" = { address_prefixes = ["10.0.2.0/24"] }
  "Database"    = { address_prefixes = ["10.0.3.0/24"] }
}
```

`for_each = var.subnets` then creates one subnet per key. Inside the
resource block, `each.key` is the subnet name and `each.value` is its
settings.

The same idea applies to the VMs. Instead of a number (`count = 3`),
we use a map where each key is a VM name and its value says which
subnet it belongs to:

```hcl
vms = {
  "vm-frontend"    = { subnet_key = "Frontend" }
  "vm-application" = { subnet_key = "Application" }
  "vm-database"    = { subnet_key = "Database" }
}
```

Because the NIC and the VM both use `each.key` as their name, they
always stay correctly paired — the Frontend VM can never accidentally
end up plugged into the Database subnet.

**Why not `count`?** With `count`, Terraform tracks resources by index
(0, 1, 2). If you ever remove the *first* item, everything shifts down
and Terraform wants to recreate VMs that didn't actually need to
change. With `for_each` and named keys, each resource is tracked by
name, so adding, removing, or reordering entries doesn't disturb the
others.

## Module flow

1. **Root module** (`main.tf`) creates the resource group, then calls:
2. **`modules/network`** — builds the VNet and loops over `var.subnets`
   with `for_each` to create the three subnets. It outputs a map of
   subnet name → subnet ID.
3. **`modules/vm`** — receives that subnet ID map, loops over `var.vms`
   with `for_each`, and for each VM: creates a NIC attached to the
   right subnet (looked up via `subnet_id_map[each.value.subnet_key]`),
   then creates the VM attached to that NIC.
4. **Root outputs** (`outputs.tf`) surface the VNet ID, subnet IDs, and
   VM private IPs so you can see what got created.

Data flows one direction: root → network module → (subnet IDs) → vm
module. Simple and easy to trace.

## How to use it

1. Open `terraform.tfvars` and change `admin_password` to something
   your own (Azure requires a strong password).
2. Log in to Azure:
   ```
   az login
   ```
3. Initialize the project (downloads the azurerm provider):
   ```
   terraform init
   ```
4. Format and check the code (optional but good habit):
   ```
   terraform fmt -recursive
   terraform validate
   ```
5. See what Terraform plans to create:
   ```
   terraform plan
   ```
6. Create everything:
   ```
   terraform apply
   ```
7. When you're done testing, clean up:
   ```
   terraform destroy
   ```

## Notes for beginners

- `terraform.tfvars` is where the actual values live — Terraform loads
  it automatically, you don't need to pass any extra flags.
- `admin_password` is marked `sensitive` in the variable definition,
  so it won't get printed in the `plan`/`apply` output on screen.
- Default VM size is `Standard_B1s`, a small and cheap size good for
  learning and testing. Change `vm_size` in `terraform.tfvars` for
  anything real.
- Want a fourth tier, like "Cache"? Add one entry to `subnets` and one
  matching entry to `vms` in `terraform.tfvars` — no resource code to
  touch.
- The `.gitignore` file keeps Terraform state files (which can contain
  sensitive data) and `*.tfvars` files out of version control by
  default.
