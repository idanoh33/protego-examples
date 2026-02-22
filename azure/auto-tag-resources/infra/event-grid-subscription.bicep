targetScope = 'subscription'

@description('Name of the Event Grid event subscription.')
param eventSubName string = 'auto-tag-createdby'

@description('Full HTTPS URL of the Azure Function webhook endpoint.')
param functionEndpointUrl string

// ── Event Grid subscription at subscription scope ──────────────────────────
// Deploying at subscription scope means every resource write in this subscription
// triggers the function — regardless of resource group.

resource eventSub 'Microsoft.EventGrid/eventSubscriptions@2022-06-15' = {
  name: eventSubName
  properties: {
    destination: {
      endpointType: 'WebHook'
      properties: {
        endpointUrl: functionEndpointUrl
      }
    }
    filter: {
      includedEventTypes: [
        'Microsoft.Resources.ResourceWriteSuccess'
      ]
    }
    eventDeliverySchema: 'EventGridSchema'
    retryPolicy: {
      maxDeliveryAttempts: 5
      eventTimeToLiveInMinutes: 60
    }
  }
}
