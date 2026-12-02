param location string
param projectPrefix string
param environment string
param tags object
param serviceBusNamespaceId string
param alertEmail string = 'operaciones-edec@ejemplo.edu.mx'

var uniqueSuffix = uniqueString(resourceGroup().id)
var logAnalyticsName = 'log-${projectPrefix}-${environment}-${uniqueSuffix}'
var appInsightsName = 'appi-${projectPrefix}-${environment}-${uniqueSuffix}'
var actionGroupName = 'ag-${projectPrefix}-${environment}-${uniqueSuffix}'

resource logAnalytics 'Microsoft.OperationalInsights/workspaces@2022-10-01' = {
  name: logAnalyticsName
  location: location
  tags: tags
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 30
  }
}

resource appInsights 'Microsoft.Insights/components@2020-02-02' = {
  name: appInsightsName
  location: location
  tags: tags
  kind: 'web'
  properties: {
    Application_Type: 'web'
    WorkspaceResourceId: logAnalytics.id
  }
}

resource actionGroup 'Microsoft.Insights/actionGroups@2023-01-01' = {
  name: actionGroupName
  location: 'global'
  tags: tags
  properties: {
    groupShortName: 'CampusOps'
    enabled: true
    emailReceivers: [
      {
        name: 'OperacionesCloudEDEC'
        emailAddress: alertEmail
        useCommonAlertSchema: true
      }
    ]
  }
}

// Alerta 1 (ALT-01): Latencia alta en recepción HTTP (> 2 segundos)
resource alertHighLatency 'Microsoft.Insights/metricAlerts@2018-03-01' = {
  name: 'alt-01-latencia-${projectPrefix}-${environment}'
  location: 'global'
  tags: tags
  properties: {
    description: 'ALT-01: El tiempo de respuesta de recepción supera el umbral SLO de 2 segundos.'
    severity: 2
    enabled: true
    scopes: [
      appInsights.id
    ]
    evaluationFrequency: 'PT1M'
    windowSize: 'PT5M'
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
      allOf: [
        {
          name: 'HighRequestDuration'
          metricName: 'requests/duration'
          metricNamespace: 'Microsoft.Insights/components'
          operator: 'GreaterThan'
          threshold: 2000
          timeAggregation: 'Average'
          criterionType: 'StaticThresholdCriterion'
        }
      ]
    }
    actions: [
      {
        actionGroupId: actionGroup.id
      }
    ]
  }
}

// Alerta 2 (ALT-02): Acumulación en cola de Service Bus (> 100 mensajes)
resource alertQueueBacklog 'Microsoft.Insights/metricAlerts@2018-03-01' = {
  name: 'alt-02-cola-${projectPrefix}-${environment}'
  location: 'global'
  tags: tags
  properties: {
    description: 'ALT-02: Más de 100 mensajes activos acumulados durante 10 min. Revisar consumidor.'
    severity: 1
    enabled: true
    scopes: [
      serviceBusNamespaceId
    ]
    evaluationFrequency: 'PT5M'
    windowSize: 'PT15M'
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
      allOf: [
        {
          name: 'HighActiveMessages'
          metricName: 'ActiveMessages'
          metricNamespace: 'Microsoft.ServiceBus/namespaces'
          operator: 'GreaterThan'
          threshold: 100
          timeAggregation: 'Maximum'
          criterionType: 'StaticThresholdCriterion'
        }
      ]
    }
    actions: [
      {
        actionGroupId: actionGroup.id
      }
    ]
  }
}

// Alerta 3 (ALT-03): Mensajes en Dead-Letter Queue (DLQ >= 1)
resource alertDeadLetterQueue 'Microsoft.Insights/metricAlerts@2018-03-01' = {
  name: 'alt-03-dlq-${projectPrefix}-${environment}'
  location: 'global'
  tags: tags
  properties: {
    description: 'ALT-03: Existen mensajes fallidos en la Dead-Letter Queue. Atender antes de 24h.'
    severity: 2
    enabled: true
    scopes: [
      serviceBusNamespaceId
    ]
    evaluationFrequency: 'PT1M'
    windowSize: 'PT5M'
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
      allOf: [
        {
          name: 'DeadLetterMessagesDetected'
          metricName: 'DeadletteredMessages'
          metricNamespace: 'Microsoft.ServiceBus/namespaces'
          operator: 'GreaterThanOrEqual'
          threshold: 1
          timeAggregation: 'Maximum'
          criterionType: 'StaticThresholdCriterion'
        }
      ]
    }
    actions: [
      {
        actionGroupId: actionGroup.id
      }
    ]
  }
}

output appInsightsConnectionString string = appInsights.properties.ConnectionString
