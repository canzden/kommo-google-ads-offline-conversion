# kommo-google-ads-offline-conversion
Simple yet production-ready AWS Lambda stack that syncs **Google Ads identifiers (gclid/gbraid)** captured on your landing page WhatsApp buttons to Kommo CRM leads and automatically uploads **offline conversions** back to Google Ads using enriched lead fields.

## How it works?
![flow-diagram](/assets/flow-diagram.png)
1. **Track outbound WhatsApp clicks**
- `logOutboundClick` uses click identifiers from the current URL or, when absent, the stored ad cookies. It sends the identifiers and the clicked page’s path (`page_path`) to the `/outbound-click-logs` endpoint.
2. **AWS Lambda**
- Stores click logs to DynamoDB with specified TTL
- Matches incoming WhatsApp messages with click logs
- Updates and enriches lead with tracking fields
- Uploads offline conversion to Google Ads based on Kommo pipeline stage
3. **Kommo Service**
- Retrieves leads and associated contacts
- Updates custom fields
4. **Google Ads API Service**
- Uses Google Ads API v26 for uploads and retractions (Python SDK 35.1.0).
- Hashes user identifiers (email/phone)
- Uploads offline conversions using the proper conversion action

## Usage
### Prerequisites
- Docker and uv
- AWS Lambda & API Gateway & DynamoDB
- Kommo API access
- Google Ads API **Basic Level** access
### Local development

```sh
uv sync --locked
uv run pre-commit install
uv run pre-commit run --all-files
```

Runtime dependencies are declared in `pyproject.toml`. Commit `uv.lock` with dependency changes. The Lambda build installs only locked runtime dependencies.

### Build and Package the app
```sh
chmod +x build.sh
./build.sh # builds package.zip
```

### Deployment
- Deploy the application via S3 upload as specified in [AWS Lambda Python Deployment Docs](https://docs.aws.amazon.com/lambda/latest/dg/python-package.html)
- Configure the environment variables in `.env.example` using AWS Secret Manager or Lambda environment variable configuration.
- Wire the endpoints `/outbound-click-logs` and `update-lead?conversion_type=GoogleAdsService.ConversionType` to Lambda function.
- Embed `outboundClickLog.js` into  your website using **Google Tag Manager**(recommended) or attach it to WhatsApp buttons with event listeners.

## License
This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.
