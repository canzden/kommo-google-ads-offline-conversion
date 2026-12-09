from google.ads.googleads.client import GoogleAdsClient
from google.auth.credentials import AnonymousCredentials
from services.google_ads_service import GoogleAdsService


def test_offline_conversions_use_v26(monkeypatch):
    from config import GoogleAdsConfig

    config = GoogleAdsConfig(True, "test", "1234567890", "1234567891", "unused.json", True, {})
    monkeypatch.setattr(
        "google.ads.googleads.oauth2.get_credentials",
        lambda *args, **kwargs: AnonymousCredentials(),
    )
    client = GoogleAdsService(config)._get_client()
    assert isinstance(client, GoogleAdsClient)
    assert client.version == "v26"
    assert client.get_service("ConversionUploadService")
    assert client.get_service("ConversionAdjustmentUploadService")
