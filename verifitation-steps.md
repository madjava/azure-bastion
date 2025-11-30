## Azure Bastion verification Steps

After deploying Azure Bastion Premium, you can verify its capabilities using the following steps:

### 1. Ensure VPN is connected (If Private deployment)

If Azure p2s VPN option was used, do have look at the [VPN](https://learn.microsoft.com/en-us/azure/vpn-gateway/point-to-site-certificate-gateway) documentation on how to connect to the deployed VPN.

If you have your/existing VPN solution you are using for this project then connect to it and verify by checking your IP matches VPN range.

### 2. Authenticate with Azure CLI

```bash
az login
az account set --subscription <your-subscription-id>
```

Because we deployed out VMs using ssh key and not username and password, get the ssh key using following command
```bash
az keyvault secret show \
  --vault-name kv-rg-bastion-mvp-demo \
  --name vm-ssh-key \
  --query value -o tsv > /tmp/vm-ssh-key.pem
```

set the required file permission
```bash
chmod 600 /tmp/vm-ssh-key.pem
```

### 3. Connect via SSH using username and password to Bastion

**Using Resource ID:**

```bash
az network bastion ssh \
  --name bastion-premium \
  --resource-group bastion-poc-rg \
  --target-resource-id /subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.Compute/virtualMachines/<vm-name> \
  --auth-type password \
  --username <vm-username>
```

**Using IP Address:**

```bash
az network bastion ssh \
  --name bastion-premium \
  --resource-group bastion-poc-rg \
  --target-ip-address <vm-private-ip> \
  --auth-type password \
  --username <vm-username>
```

or

```bash
az network bastion ssh \
  --name <bastion-name> \
  --resource-group <rg> \
  --target-ip-address <vm-ip> \
  --auth-type AAD \
  --username <entra-username>
```

**Example with Key Vault SSH Key (Resource ID):**

```bash
# Retrieve SSH private key from Key Vault and use for authentication
az network bastion ssh \
  --name bastion-premium \
  --resource-group bastion-poc-rg \
  --target-resource-id /subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.Compute/virtualMachines/<vm-name> \
  --auth-type ssh-key \
  --username azureuser \
  --ssh-key /tmp/vm-ssh-key.pem
```

**Example with Key Vault SSH Key (IP Address):**

```bash
# Retrieve SSH private key from Key Vault and use for authentication
# This is for admin or break-glass. Keyvault RBAC should be limited
az network bastion ssh \
  --name bastion-premium \
  --resource-group bastion-poc-rg \
  --target-ip-address <vm-private-ip> \
  --auth-type ssh-key \
  --username azureuser \
  --ssh-key /tmp/vm-ssh-key.pem
```

```bash
# Preferred, Login via user Entra ID credentials for authentication
az network bastion ssh \
  --name <bastion-name> \
  --resource-group <rg> \
  --target-ip-address <vm-ip> \
  --auth-type AAD \
  --username <entra-username>
```

### 4. Connect via RDP using Bastion

**Using Resource ID:**

```bash
az network bastion tunnel \
  --name bastion-premium \
  --resource-group bastion-poc-rg \
  --target-resource-id /subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.Compute/virtualMachines/<vm-name> \
  --resource-port 3389 \
  --port 53389
```

**Using IP Address:**

```bash
az network bastion tunnel \
  --name bastion-svc \
  --resource-group rg-bastion-mvp-demo \
  --target-resource-id $(az vm show -g rg-bastion-mvp-demo -n <VM-NAME> --query id -o tsv) \
  --resource-port 3389 \
  --port 53389
```

Replace <VM-NAME> with the VM name.

Open Microsoft Remote Desktop (macOS)

Connect to:

```code
localhost:53389
```

Enter your Windows username/password → You are in.

### 5. Browser Access

Use the Shareable Link generated in Azure Bastion, see [Create a shareable link for Bastion](https://learn.microsoft.com/en-us/azure/bastion/shareable-link) Azure documentation

### 6. File Transfer

**Upload file using Resource ID:**

```bash
az network bastion file-upload \
  --name bastion-premium \
  --resource-group bastion-poc-rg \
  --target-resource-id /subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.Compute/virtualMachines/<vm-name> \
  --local-path /path/to/local/file
```

**Upload file using IP Address:**

```bash
az network bastion tunnel \
  --name bastion-svc \
  --resource-group rg-bastion-mvp-demo \
  --target-ip-address 10.2.0.4 \
  --resource-port 22 \
  --port 5022
```

Then upload a file:

```bash
scp -i /tmp/vm-ssh-key.pem -P 5022 <the_file_path> azureuser@localhost:/home/azureuser/
```

### 7. Tunneling (Port Forwarding)

**Using Resource ID:**

```bash
az network bastion tunnel \
  --name bastion-premium \
  --resource-group bastion-poc-rg \
  --target-resource-id /subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.Compute/virtualMachines/<vm-name> \
  --resource-port 22 \
  --port 5022
```

**Using IP Address:**

```bash
az network bastion tunnel \
  --name bastion-svc \
  --resource-group rg-bastion-mvp-demo \
  --target-ip-address 10.2.0.4 \
  --resource-port 22 \
  --port 5022
```

Then connect via

```bash
 ssh azureuser@localhost -p 5022 -i /tmp/vm-ssh-key
 ```

### Notes

- **Resource ID method**: Requires VM to be in the same subscription and have appropriate RBAC permissions
- **IP Address method**: Works with any VM in connected virtual networks, including on-premises resources via VPN/ExpressRoute
- Replace `<vm-private-ip>` with the actual private IP address of your target VM
- IP-based connections are particularly useful for connecting to on-premises resources or VMs in different subscriptions
- **Key Vault Authentication**: Ensure you have appropriate permissions to read secrets from the Key Vault
- **SSH Key Format**: The SSH key stored in Key Vault should be in PEM format
- Replace `kv-name` with your actual Key Vault name and ensure you have access permissions

### Troubleshoot

As always, there may be errors you may see when you follow steps above that i did not experience. Hopefully the error messages are useful in figuring out what you need to do to get things up an running.

These may include:

- Resource limitations on Vm SKUs as i was running this on my personal pay-as-you-go Azure account i experienced and had to up my limits
- Permissions, as i was "Owner" i did experience any issues
- Resource recreation order, especially with Key Vaults and values

Read more about the architecture on my project blogs titled [Azure Bastion Capabilities](https://madjava.github.io/blogs/projects/azure-bastion-capabilities/).
