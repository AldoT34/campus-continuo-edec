targetScope = 'resourceGroup'

@description('Nombre del ambiente (dev o prod)')
param environment string

@description('Ubicación de los recursos en Azure')
param location string = resourceGroup().location

@description('Prefijo institucional del proyecto')
param projectPrefix string = 'campuscontinuo'

@description('Etiquetas obligatorias de gobierno')
param tags object = {
  Proyecto: 'CampusContinuo'
  Ambiente: environment
  Materia: 'ComputacionEnLaNube'
  Responsable: 'AldoTorres'
}

module observability 'modules/observability.bicep' = {
  name: 'deploy-observability-${environment}'
  params: { module observability 'modules/observability.bicep' = {
  name: 'deploy-observability-${environment}'
  params: {
    location: location
    projectPrefix: projectPrefix
    environment: environment
    tags: tags
    serviceBusNamespaceId: servicebus.outputs.serviceBusNamespaceId
  }
}

    location: location
    projectPrefix: projectPrefix
    environment: environment
    tags: tags
  }
}

module storage 'modules/storage.bicep' = {
  name: 'deploy-storage-${environment}'
  params: {
    location: location
    projectPrefix: projectPrefix
    environment: environment
    tags: tags
  }
}

module servicebus 'modules/servicebus.bicep' = {
  name: 'deploy-servicebus-${environment}'
  params: {
    location: location
    projectPrefix: projectPrefix
    environment: environment
    tags: tags
  }
}

module app 'modules/app.bicep' = {
  name: 'deploy-app-${environment}'
  params: {
    location: location
    projectPrefix: projectPrefix
    environment: environment
    storageAccountName: storage.outputs.storageAccountName
    serviceBusNamespace: servicebus.outputs.serviceBusNamespace
    appInsightsConnectionString: observability.outputs.appInsightsConnectionString
    tags: tags
  }
}

module governance 'modules/governance.bicep' = {
  name: 'deploy-governance-${environment}'
  params: {
    functionPrincipalId: app.outputs.functionPrincipalId
    storageAccountName: storage.outputs.storageAccountName
    serviceBusNamespace: servicebus.outputs.serviceBusNamespace
  }
}

