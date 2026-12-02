param location string
param projectPrefix string
param environment string
param tags object

var uniqueSuffix = uniqueString(resourceGroup().id)
var sbNamespaceName = 'sb-${projectPrefix}-${environment}-${uniqueSuffix}'

resource serviceBusNamespace 'Microsoft.ServiceBus/namespaces@2022-10-01-preview' = {
  name: sbNamespaceName
  location: location
  tags: tags
  sku: {
    name: 'Standard'
    tier: 'Standard'
  }
  properties: {
    minimumTlsVersion: '1.2'
  }
}

resource topicSolicitudes 'Microsoft.ServiceBus/namespaces/topics@2022-10-01-preview' = {
  parent: serviceBusNamespace
  name: 'topic-solicitudes'
}

resource subDocumentos 'Microsoft.ServiceBus/namespaces/topics/subscriptions@2022-10-01-preview' = {
  parent: topicSolicitudes
  name: 'sub-documentos'
  properties: {
    maxDeliveryCount: 5
    deadLetteringOnMessageExpiration: true
  }
}

resource subExpediente 'Microsoft.ServiceBus/namespaces/topics/subscriptions@2022-10-01-preview' = {
  parent: topicSolicitudes
  name: 'sub-expediente'
  properties: {
    maxDeliveryCount: 5
    deadLetteringOnMessageExpiration: true
  }
}

resource subNotificaciones 'Microsoft.ServiceBus/namespaces/topics/subscriptions@2022-10-01-preview' = {
  parent: topicSolicitudes
  name: 'sub-notificaciones'
  properties: {
    maxDeliveryCount: 5
    deadLetteringOnMessageExpiration: true
  }
}

output serviceBusNamespace string = serviceBusNamespace.name
output serviceBusNamespaceId string = serviceBusNamespace.id
