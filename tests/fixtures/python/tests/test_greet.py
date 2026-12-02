from app.greet import English, French, welcome


def test_welcome_english():
    assert welcome(English(), "a") == "Hello a"


def test_welcome_french():
    assert welcome(French(), "a") == "Bonjour a"
