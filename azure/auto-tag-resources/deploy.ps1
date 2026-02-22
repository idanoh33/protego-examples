<#
.SYNOPSIS
    Deploys the Azure auto-tag solution across an entire tenant.

.DESCRIPTION
    Runs six steps in sequence:
      1. Connect to the tenant and enumerate enabled subscriptions
      2. Deploy Function App infrastructure via Bicep
      3. Retrieve the managed identity principalId from deployment output
      4. Assign Tag Contributor on every enabled subscription
      5. Pause for function code deployment (zip deploy or VS Code publish)
      6. Deploy the Event Grid subscription to every subscription

.NOTES
    Requirements:
      - Azure CLI (az) authenticated with Owner or Contributor
      - Bicep CLI (bundled with Azure CLI 2.20+)
      - PowerShell 7+
#>

# ── Configuration — edit these before running ──────────────────────────────

$TenantId          = 'xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx'
$InfraSubscription = 'xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx'  # Subscription to host the Function App
$ResourceGroup     = 'rg-autotag'
$Location          = 'eastus'
$BicepTemplate     = "$PSScriptRoot/infra/function-app.bicep"
$EventGridTemplate = "$PSScriptRoot/infra/event-grid-subscription.bicep"
$FunctionName      = 'auto-tag-createdby'   # Must match the function folder name

# ── Step 1: Connect and enumerate subscriptions ────────────────────────────

Write-Host "`n[1/6] Connecting to tenant $TenantId ..." -ForegroundColor Cyan
az login --tenant $TenantId --output none

$subscriptions = az account list --query "[?state=='Enabled'].id" --output tsv
Write-Host "Found $($subscriptions.Count) enabled subscription(s)."

# ── Step 2: Deploy Function App infrastructure ─────────────────────────────

Write-Host "`n[2/6] Deploying Function App infrastructure ..." -ForegroundColor Cyan
az group create --name $ResourceGroup --location $Location --subscription $InfraSubscription --output none

$deployment = az deployment group create `
    --subscription $InfraSubscription `
    --resource-group $ResourceGroup `
    --template-file $BicepTemplate `
    --output json | ConvertFrom-Json

$principalId      = $deployment.properties.outputs.principalId.value
$functionAppName  = $deployment.properties.outputs.functionAppName.value
$functionEndpoint = "https://$($deployment.properties.outputs.functionAppHostname.value)/api/$FunctionName"

Write-Host "Function App: $functionAppName"
Write-Host "Managed Identity Principal ID: $principalId"

# ── Step 3: Assign Tag Contributor on every enabled subscription ───────────

Write-Host "`n[3/6] Assigning Tag Contributor role on all subscriptions ..." -ForegroundColor Cyan

# Tag Contributor role definition ID (built-in, same across all tenants)
$tagContributorRoleId = '4a9ae827-6dc8-4573-8ac7-8239d42aa03f'

foreach ($subId in $subscriptions) {
    $scope = "/subscriptions/$subId"
    $existing = az role assignment list `
        --assignee $principalId `
        --role $tagContributorRoleId `
        --scope $scope `
        --output json | ConvertFrom-Json

    if ($existing.Count -eq 0) {
        az role assignment create `
            --assignee-object-id $principalId `
            --assignee-principal-type ServicePrincipal `
            --role $tagContributorRoleId `
            --scope $scope `
            --output none
        Write-Host "  Assigned on subscription $subId"
    } else {
        Write-Host "  Already assigned on subscription $subId"
    }
}

# ── Step 4: Deploy function code ───────────────────────────────────────────

Write-Host "`n[4/6] Deploy function code now." -ForegroundColor Yellow
Write-Host "  Option A (zip deploy):"
Write-Host "    cd $PSScriptRoot/function"
Write-Host "    func azure functionapp publish $functionAppName"
Write-Host ""
Write-Host "  Option B: Use the Azure Functions VS Code extension."
Write-Host ""
Read-Host "Press Enter once the function is deployed and running"

# ── Step 5: Verify the function is reachable ──────────────────────────────

Write-Host "`n[5/6] Verifying function endpoint is reachable ..." -ForegroundColor Cyan
$status = (Invoke-WebRequest -Uri $functionEndpoint -Method Options -SkipHttpErrorCheck).StatusCode
if ($status -ge 200 -and $status -lt 500) {
    Write-Host "  Endpoint returned HTTP $status — looks good."
} else {
    Write-Warning "  Endpoint returned HTTP $status. Check the function deployment before continuing."
    Read-Host "Press Enter to continue anyway (or Ctrl+C to abort)"
}

# ── Step 6: Deploy Event Grid subscription to every subscription ───────────

Write-Host "`n[6/6] Deploying Event Grid subscriptions ..." -ForegroundColor Cyan
foreach ($subId in $subscriptions) {
    Write-Host "  Deploying to subscription $subId ..."
    az deployment sub create `
        --subscription $subId `
        --location $Location `
        --template-file $EventGridTemplate `
        --parameters functionEndpointUrl=$functionEndpoint `
        --output none
    Write-Host "  Done."
}

Write-Host "`nDeployment complete." -ForegroundColor Green
Write-Host "Every new resource in your tenant will now be tagged with CreatedBy and CreatedDate."
