@description('Base name used for all resources.')
param baseName string = 'autotag'

@description('Azure region for all resources.')
param location string = resourceGroup().location

var storageAccountName = '${baseName}sa${uniqueString(resourceGroup().id)}'
var hostingPlanName = '${baseName}-plan'
var functionAppName = '${baseName}-fn'

// ── Storage account (required by Functions runtime) ────────────────────────

resource storageAccount 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: storageAccountName
  location: location
  sku: { name: 'Standard_LRS' }
  kind: 'StorageV2'
  properties: {
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
  }
}

// ── Linux Consumption plan ─────────────────────────────────────────────────

resource hostingPlan 'Microsoft.Web/serverfarms@2022-03-01' = {
  name: hostingPlanName
  location: location
  sku: { name: 'Y1', tier: 'Dynamic' }
  kind: 'linux'
  properties: { reserved: true }
}

// ── Function App with system-assigned managed identity ─────────────────────

resource functionApp 'Microsoft.Web/sites@2022-03-01' = {
  name: functionAppName
  location: location
  kind: 'functionapp,linux'
  identity: { type: 'SystemAssigned' }
  properties: {
    serverFarmId: hostingPlan.id
    siteConfig: {
      linuxFxVersion: 'Python|3.11'
      appSettings: [
        { name: 'AzureWebJobsStorage', value: 'DefaultEndpointsProtocol=https;AccountName=${storageAccount.name};EndpointSuffix=${environment().suffixes.storage};AccountKey=${storageAccount.listKeys().keys[0].value}' }
        { name: 'WEBSITE_CONTENTAZUREFILECONNECTIONSTRING', value: 'DefaultEndpointsProtocol=https;AccountName=${storageAccount.name};EndpointSuffix=${environment().suffixes.storage};AccountKey=${storageAccount.listKeys().keys[0].value}' }
        { name: 'WEBSITE_CONTENTSHARE', value: toLower(functionAppName) }
        { name: 'FUNCTIONS_EXTENSION_VERSION', value: '~4' }
        { name: 'FUNCTIONS_WORKER_RUNTIME', value: 'python' }
      ]
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
    }
    httpsOnly: true
  }
}

// ── Outputs ────────────────────────────────────────────────────────────────

@description('Principal ID of the function app managed identity. Use this to assign Tag Contributor on each subscription.')
output principalId string = functionApp.identity.principalId

@description('Default hostname of the function app.')
output functionAppHostname string = functionApp.properties.defaultHostName

@description('Function app name (needed for Event Grid subscription endpoint URL).')
output functionAppName string = functionApp.name
