"""Mini program uploads use raw PUT without shipping an OSS SDK or credentials."""
from datetime import timedelta

from app.core.security import utcnow
from app.db.models import MediaAsset
from tests.conftest import data, login
from tests.test_oss_storage import IMAGE, enable_oss, ticket


def test_direct_upload_binds_owner_key_method_mime_and_preserves_finalization(client, monkeypatch):
    owner, _ = login(client)
    other, _ = login(client, "other-mini")
    _, _, objects, bucket = enable_oss(client, monkeypatch)
    upload = ticket(client, owner)
    path = f"/api/v1/media/{upload['asset_id']}/direct-upload-url"
    assert client.post(path).status_code == 401
    assert client.post(path, headers=other).status_code == 404
    calls = []

    def sign(method, key, seconds, **kwargs):
        calls.append((method, key, seconds, kwargs))
        return "https://test-bucket.oss-cn-hangzhou.aliyuncs.com/signed-object"

    monkeypatch.setattr(bucket, "sign_url", sign)
    response = client.post(path, headers=owner)
    result = data(response)
    assert "no-store" in response.headers["Cache-Control"]
    assert result["method"] == "PUT"
    assert result["headers"] == {"Content-Type": "image/png"}
    assert calls[0][0:2] == ("PUT", upload["object_key"])
    assert calls[0][3]["headers"] == result["headers"]
    assert "secret" not in response.text.lower()
    objects[upload["object_key"]] = (IMAGE, "image/png")
    data(client.post(f"/api/v1/media/{upload['asset_id']}/complete", headers=owner, json={}))
    assert client.post(path, headers=owner).status_code == 409


def test_direct_upload_rechecks_consent_and_expiry(client):
    owner, _ = login(client)
    upload = ticket(client, owner)
    path = f"/api/v1/media/{upload['asset_id']}/direct-upload-url"
    result = data(client.post(path, headers=owner))
    assert "purpose=upload" in result["upload_url"]
    data(client.delete("/api/v1/users/me/consents/PRIVACY", headers=owner))
    assert client.post(path, headers=owner).status_code == 403
    with client.app.state.runtime.db.session() as db:
        db.get(MediaAsset, upload["asset_id"]).expires_at = utcnow() - timedelta(seconds=1)
    assert client.post(path, headers=owner).status_code == 409
