#!/bin/bash

# =============================
# Azure Bastion RBAC Setup Script
# =============================

# Variables (update these before running)
SUBSCRIPTION_ID="<your-subscription-id>"
RESOURCE_GROUP="<your-resource-group>"
BASTION_NAME="<your-bastion-name>"

# Login to Azure
az login
az account set --subscription $SUBSCRIPTION_ID

echo "Creating Entra ID groups..."
# Create groups
az ad group create --display-name "Bastion-Connect" --mail-nickname "BastionConnect" --security-enabled true
az ad group create --display-name "Bastion-UploadDownload" --mail-nickname "BastionUploadDownload" --security-enabled true
az ad group create --display-name "Bastion-UploadOnly" --mail-nickname "BastionUploadOnly" --security-enabled true

echo "Retrieving group object IDs..."
CONNECT_GROUP_ID=$(az ad group show --group "Bastion-Connect" --query id -o tsv)
UPLOAD_DOWNLOAD_GROUP_ID=$(az ad group show --group "Bastion-UploadDownload" --query id -o tsv)
UPLOAD_ONLY_GROUP_ID=$(az ad group show --group "Bastion-UploadOnly" --query id -o tsv)

echo "Creating custom roles for Bastion file transfer..."
# Create JSON files for custom roles
cat <<EOF > bastion-upload-download.json
{
  "Name": "Bastion File Transfer Full",
  "IsCustom": true,
  "Description": "Allows upload and download via Bastion",
  "Actions": ["Microsoft.Network/bastionHosts/fileTransfer/action"],
  "NotActions": [],
  "AssignableScopes": ["/subscriptions/$SUBSCRIPTION_ID"]
}
EOF

cat <<EOF > bastion-upload-only.json
{
  "Name": "Bastion File Upload Only",
  "IsCustom": true,
  "Description": "Allows upload only via Bastion",
  "Actions": ["Microsoft.Network/bastionHosts/fileUpload/action"],
  "NotActions": [],
  "AssignableScopes": ["/subscriptions/$SUBSCRIPTION_ID"]
}
EOF

# Create roles
az role definition create --role-definition bastion-upload-download.json
az role definition create --role-definition bastion-upload-only.json

echo "Assigning built-in roles to Bastion-Connect group..."
az role assignment create --assignee $CONNECT_GROUP_ID --role "Reader" --scope /subscriptions/$SUBSCRIPTION_ID/resourceGroups/$RESOURCE_GROUP/providers/Microsoft.Network/bastionHosts/$BASTION_NAME
az role assignment create --assignee $CONNECT_GROUP_ID --role "Virtual Machine User Login" --scope /subscriptions/$SUBSCRIPTION_ID/resourceGroups/$RESOURCE_GROUP

echo "Assigning custom roles to file transfer groups..."
az role assignment create --assignee $UPLOAD_DOWNLOAD_GROUP_ID --role "Bastion File Transfer Full" --scope /subscriptions/$SUBSCRIPTION_ID/resourceGroups/$RESOURCE_GROUP/providers/Microsoft.Network/bastionHosts/$BASTION_NAME
az role assignment create --assignee $UPLOAD_ONLY_GROUP_ID --role "Bastion File Upload Only" --scope /subscriptions/$SUBSCRIPTION_ID/resourceGroups/$RESOURCE_GROUP/providers/Microsoft.Network/bastionHosts/$BASTION_NAME

echo "Setup complete!"
