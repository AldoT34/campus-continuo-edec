param functionPrincipalId string
param storageAccountName string
param serviceBusNamespace string

resource existingStorage 'Microsoft.Storage/storageAccounts@2023-01-01' existing = {
  name: storageAccountName
}

resource existingServiceBus 'Microsoft.ServiceBus/namespaces@2022-10-01-preview' existing = {
  name: serviceBusNamespace
}

// Roles RBAC integrados de Azure (Cero secretos / Managed Identity)
var blobDataContributorRoleId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', 'ba92f5b4-2d11-453d-a403-e96b0029c9fe')
var tableDataContributorRoleId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '0a9a7e1f-b9d0-4cc4-a60d-0319b160aaa3')
var sbDataOwnerRoleId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '090c5cfd-751d-490a-894a-3ce6f1109419')

resource storageBlobRbac 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(existingStorage.id, functionPrincipalId, blobDataContributorRoleId)
  scope: existingStorage
  properties: {
    roleDefinitionId: blobDataContributorRoleId
    principalId: functionPrincipalId
    principalType: 'ServicePrincipal'
  }
}

resource storageTableRbac 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(existingStorage.id, functionPrincipalId, tableDataContributorRoleId)
  scope: existingStorage
  properties: {
    roleDefinitionId: tableDataContributorRoleId
    principalId: functionPrincipalId
    principalType: 'ServicePrincipal'
  }
}

resource serviceBusRbac 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(existingServiceBus.id, functionPrincipalId, sbDataOwnerRoleId)
  scope: existingServiceBus
  properties: {
    roleDefinitionId: sbDataOwnerRoleId
    principalId: functionPrincipalId
    principalType: 'ServicePrincipal'
  }
}
