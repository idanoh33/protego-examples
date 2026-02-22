import logging
from datetime import datetime, timezone

import azure.functions as func
import requests
from azure.identity import DefaultAzureCredential

# Credential is initialised once at module load so it's reused across warm invocations.
credential = DefaultAzureCredential()


def main(event: func.EventGridEvent) -> None:
    data = event.get_json()
    resource_id = data.get("resourceUri")

    # Extract caller identity.
    # Humans: UPN claim  (e.g. john.doe@company.com)
    # Service principals / automation: appid claim  (GUID)
    claims = data.get("claims", {})
    caller = claims.get(
        "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/upn"
    ) or claims.get("appid")

    if not caller or not resource_id:
        logging.warning("Missing caller or resourceUri in event payload — skipping.")
        return

    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")

    token = credential.get_token("https://management.azure.com/.default").token
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json",
    }

    # Use the dedicated Tags endpoint with Merge so existing tags are preserved.
    tags_url = (
        f"https://management.azure.com{resource_id}"
        "/providers/Microsoft.Resources/tags/default?api-version=2024-03-01"
    )

    response = requests.patch(
        tags_url,
        headers=headers,
        json={
            "operation": "Merge",
            "properties": {
                "tags": {
                    "CreatedBy": caller,
                    "CreatedDate": now,
                }
            },
        },
    )

    if response.status_code in (200, 201):
        logging.info("Tagged %s — CreatedBy=%s", resource_id, caller)
    else:
        # Log and return — do not raise so Event Grid does not retry on permanently
        # untaggable resource types (those that return 4xx).
        logging.warning(
            "Tagging failed for %s: HTTP %s — %s",
            resource_id,
            response.status_code,
            response.text,
        )
