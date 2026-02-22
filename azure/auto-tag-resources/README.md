# Auto-Tag Azure Resources at Creation Time

Full source code for the article: [Auto-Tagging Azure Resources at Creation Time: An Event-Driven Governance Solution](https://protego.me/blog/azure-auto-tag-event-driven-governance)

Automatically applies `CreatedBy` and `CreatedDate` tags to every Azure resource the moment it is created — regardless of who or what created it. No user input required.

---

## Architecture

```
Resource created anywhere in the tenant
        │
        ▼
  Azure Event Grid  ──── Microsoft.Resources.ResourceWriteSuccess
        │
        ▼
  Azure Function (Python)
        │
        ├── Extracts caller identity from the event payload
        │   (UPN for humans, appId for service principals)
        │
        └── Calls the Azure Resource Tags API (PATCH / Merge)
                │
                ▼
        CreatedBy + CreatedDate applied to the resource
```

---

## Contents

```
function/
  __init__.py                  Event Grid trigger function (Python)
  function.json                Trigger binding definition
  host.json                    Function host configuration
  requirements.txt             Python dependencies

infra/
  function-app.bicep           Storage account + Consumption plan + Function App
  event-grid-subscription.bicep  Subscription-scoped Event Grid subscription

deploy.ps1                     End-to-end deployment script (PowerShell)
```

---

## Prerequisites

- Azure CLI (`az`) logged in with Owner or Contributor on the target subscriptions
- Azure Functions Core Tools v4
- Bicep CLI (bundled with Azure CLI 2.20+)
- PowerShell 7+
- GitHub CLI (`gh`) — optional, only needed if cloning via this repo

---

## Deployment

1. Clone this repository
2. Open `deploy.ps1` and fill in the variables at the top of the file
3. Run the script:

```powershell
.\deploy.ps1
```

The script will:
1. Connect to your tenant and enumerate enabled subscriptions
2. Deploy the Function App infrastructure via Bicep
3. Retrieve the managed identity `principalId` from the deployment output
4. Assign `Tag Contributor` on every enabled subscription
5. Pause for you to deploy the function code (zip deploy or VS Code publish)
6. Deploy an Event Grid subscription to every Azure subscription

---

## Result

After deployment, every resource created by anyone gets tagged within seconds:

```
CreatedBy:   john.doe@company.com
CreatedDate: 2026-01-15T09:42:11Z
```

For service principal / automation actions:

```
CreatedBy:   a1b2c3d4-xxxx-xxxx-xxxx-xxxxxxxxxxxx  (appId)
CreatedDate: 2026-01-15T09:42:11Z
```

---

## Notes

- The Tags API uses `Merge` — existing tags on the resource are never overwritten.
- Some resource types don't support tags. The function logs these as warnings and does not retry.
- The Consumption plan is intentional. Cold starts are acceptable for an async tagging workflow.
- The function must be deployed and running **before** you create the Event Grid subscription (Azure validates the webhook endpoint at creation time).
