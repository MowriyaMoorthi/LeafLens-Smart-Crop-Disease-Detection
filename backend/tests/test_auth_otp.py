from app.api.v1.endpoints import auth


def test_phone_normalization_and_otp_generation():
    normalized = auth.normalize_phone("+91 98765 43210")
    assert normalized == "+919876543210"

    otp = auth.generate_otp()
    assert len(otp) == 6
    assert otp.isdigit()


def test_twilio_trial_mode_error_message():
    message = auth.build_sms_error_message(
        RuntimeError(
            "No Twilio trial phone number is assigned for messaging to this destination number. "
            "Please add the 'to' number as a verified recipient."
        )
    )

    assert "Twilio" in message
    assert "verified recipient" in message.lower()


def test_google_or_firebase_token_verification_fallback(monkeypatch):
    calls = []

    def fake_google_verify(token, request, audience):
        calls.append(("google", token, audience))
        raise ValueError("bad audience")

    def fake_firebase_verify(token):
        calls.append(("firebase", token))
        return {"email": "demo@example.com", "name": "Demo User", "uid": "abc123"}

    monkeypatch.setattr(auth.id_token, "verify_oauth2_token", fake_google_verify)
    monkeypatch.setattr(auth.firebase_auth, "verify_id_token", fake_firebase_verify)
    monkeypatch.setattr(auth.settings, "GOOGLE_CLIENT_ID", "test-client-id")

    decoded = auth.verify_google_or_firebase_id_token("fake-token")

    assert decoded["email"] == "demo@example.com"
    assert calls[0][0] == "google"
    assert calls[1][0] == "firebase"
